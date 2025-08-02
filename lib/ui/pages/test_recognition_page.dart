import 'dart:math';
import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;

// Data Models
class FaceModel {
  final String name;
  final List<double> embedding;

  FaceModel(this.name, this.embedding);
}

class FaceRecognitionResult {
  final bool recognized;
  final double distance;
  final FaceModel? faceModel;
  final List<double> embedding;

  FaceRecognitionResult({
    required this.recognized,
    required this.distance,
    this.faceModel,
    required this.embedding,
  });
}

class TestRecognitionPage extends StatefulWidget {
  const TestRecognitionPage({super.key});

  @override
  State<TestRecognitionPage> createState() => _TestRecognitionPageState();
}

class _TestRecognitionPageState extends State<TestRecognitionPage>
    with WidgetsBindingObserver {
  CameraController? _controller;
  late FaceDetector _faceDetector;
  bool _isBusy = false;
  bool _isCameraInitialized = false;
  late Interpreter _interpreter;
  List<FaceRecognitionResult> _recognitionResults = [];
  final List<FaceModel> _knownFaces = [];
  bool _processingEnabled = true;
  int _frameCount = 0;
  Uint8List? _resizedFaceBytes;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadModel();
    _initializeFaceDetector();
    _initializeCamera();
  }

  void _initializeFaceDetector() {
    _faceDetector = FaceDetector(
      options: FaceDetectorOptions(
        performanceMode: FaceDetectorMode.fast, // Use fast mode
        enableContours: false,
        enableClassification: false,
        enableLandmarks: false, // Need landmarks for alignment
        enableTracking: false,
      ),
    );
  }

  Future<void> _loadModel() async {
    try {
      _interpreter = await Interpreter.fromAsset(
        "assets/model/mobilefacenet.tflite",
      );
    } catch (e) {
      debugPrint("Model loading error: $e");
    }
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      final frontCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
      );

      _controller = CameraController(
        frontCamera,
        ResolutionPreset.low,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );

      await _controller!.initialize();
      if (!mounted) return;

      setState(() {
        _isCameraInitialized = true;
      });
      _controller!.startImageStream(_performFaceDetection);
    } catch (e) {
      debugPrint("Camera initialization error: $e");
    }
  }

  Future<void> _performFaceDetection(CameraImage image) async {
    if (_isBusy || !_processingEnabled || !mounted || _controller == null)
      return;
    _isBusy = true;

    try {
      // Process only every 3rd frame
      if (_frameCount++ % 200 != 0) {
        _isBusy = false;
        return;
      }

      // Create input image for face detection
      final inputImage = _createInputImage(image);
      final faces = await _faceDetector.processImage(inputImage);

      print("found ${faces.length} faces");
      if (faces.isEmpty) {
        setState(() => _recognitionResults = []);
        _isBusy = false;
        return;
      }

      // Convert entire image once per frame
      final rgbImage = _convertYUV420toImage(image);
      final results = <FaceRecognitionResult>[];

      // Process only the first face (main face) for performance
      final face = faces.first;
      final croppedImage = _croppedAndResized(face, rgbImage);

      if (croppedImage != null && croppedImage.width > 0) {
        final pngBytes = Uint8List.fromList(img.encodePng(croppedImage));
        final embedding = _getFaceEmbedding(croppedImage);
        if (embedding != null) {
          results.add(_recognizedFace(embedding));
        }
        if (mounted) {
          setState(() => _resizedFaceBytes = pngBytes);
        }
      }

      if (mounted) {
        setState(() => _recognitionResults = results);

        print("found ${faces.length} faces");
      }
    } catch (e, stack) {
      debugPrint("Face processing error: $e");
      debugPrint("Stack trace: $stack");

      // Temporarily disable processing on errors
      setState(() => _processingEnabled = false);
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _processingEnabled = true);
      });
    } finally {
      _isBusy = false;
    }
  }

  InputImage _createInputImage(CameraImage image) {
    final bytes = _convertYUV420toNV21(image);
    final format = InputImageFormat.nv21;

    return InputImage.fromBytes(
      bytes: bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: _getRotation(),
        format: format,
        bytesPerRow: image.planes[0].bytesPerRow,
      ),
    );
  }

  Uint8List _convertYUV420toNV21(CameraImage image) {
    final yPlane = image.planes[0];
    final uPlane = image.planes[1];
    final vPlane = image.planes[2];

    final yBuffer = yPlane.bytes;
    final uBuffer = uPlane.bytes;
    final vBuffer = vPlane.bytes;

    final nv21 = Uint8List(yBuffer.length + uBuffer.length + vBuffer.length);
    nv21.setRange(0, yBuffer.length, yBuffer);

    // Correctly interleave V and U planes (VU order)
    int index = yBuffer.length;
    for (int i = 0; i < uBuffer.length; i++) {
      nv21[index++] = vBuffer[i];
      nv21[index++] = uBuffer[i];
    }
    return nv21;
  }

  InputImageRotation _getRotation() {
    return InputImageRotation.rotation270deg;
  }

  img.Image? _croppedAndResized(Face face, img.Image image) {
    try {
      // Rotate the image manually if needed
      final rotated = img.copyRotate(
        image,
        angle: 270,
      ); // Rotate image to match camera preview

      // Now crop the face region from the rotated image
      final cropX = face.boundingBox.left.toInt();
      final cropY = face.boundingBox.top.toInt();
      final cropWidth = face.boundingBox.width.toInt();
      final cropHeight = face.boundingBox.height.toInt();

      final cropped = img.copyCrop(
        rotated,
        x: cropX.clamp(0, rotated.width - 1),
        y: cropY.clamp(0, rotated.height - 1),
        width: cropWidth.clamp(0, rotated.width - cropX),
        height: cropHeight.clamp(0, rotated.height - cropY),
      );

      return img.copyResize(cropped, width: 112, height: 112);
    } catch (e) {
      debugPrint("Face cropping error: $e");
      return null;
    }
  }

  img.Image _convertYUV420toImage(CameraImage image) {
    final width = image.width;
    final height = image.height;
    final rgbImage = img.Image(width: width, height: height);

    final yPlane = image.planes[0];
    final uPlane = image.planes[1];
    final vPlane = image.planes[2];

    final yBuffer = yPlane.bytes;
    final uBuffer = uPlane.bytes;
    final vBuffer = vPlane.bytes;

    for (int y = 0; y < height; y++) {
      final int uvRow = (y ~/ 2) * uPlane.bytesPerRow;

      for (int x = 0; x < width; x++) {
        // Calculate Y index with bounds checking
        final int yIndex = (y * yPlane.bytesPerRow) + x;
        if (yIndex >= yBuffer.length) continue;
        final int yValue = yBuffer[yIndex];

        // Calculate UV index with bounds checking
        final int uvX = (x ~/ 2) * 2;
        final int uvIndex = uvRow + uvX;

        if (uvIndex >= uBuffer.length || uvIndex + 1 >= vBuffer.length)
          continue;

        final int uValue = uBuffer[uvIndex];
        final int vValue = vBuffer[uvIndex + 1];

        // Convert YUV to RGB
        int r = (yValue + 1.402 * (vValue - 128)).clamp(0, 255).toInt();
        int g =
            (yValue - 0.344136 * (uValue - 128) - 0.714136 * (vValue - 128))
                .clamp(0, 255)
                .toInt();
        int b = (yValue + 1.772 * (uValue - 128)).clamp(0, 255).toInt();

        rgbImage.setPixelRgb(x, y, r, g, b);
      }
    }

    return rgbImage;
  }

  List<double>? _getFaceEmbedding(img.Image image) {
    print("getting face embedding");
    try {
      var input = Float32List(1 * 112 * 112 * 3);
      // Get RGB pixel data
      final pixelData = image.getBytes(order: img.ChannelOrder.rgb);

      // Normalize and populate input buffer
      for (int i = 0; i < 112 * 112; i++) {
        final pixelIndex = i * 3;
        // input[i] = pixelData[pixelIndex] / 255.0; // R
        // input[i + 112 * 112] = pixelData[pixelIndex + 1] / 255.0; // G
        // input[i + 2 * 112 * 112] = pixelData[pixelIndex + 2] / 255.0; // B

        // normalize between [-1,1] with mean and std of 128
        input[i] = (pixelData[pixelIndex] - 128) / 128; // R
        input[i + 112 * 112] = (pixelData[pixelIndex + 1] - 128) / 128.0; // G
        input[i + 2 * 112 * 112] =
            (pixelData[pixelIndex + 2] - 128) / 128.0; // B
      }
      var output = List.filled(192, 0.0).reshape([1, 192]);

      // Run inference
      _interpreter.run(input.reshape([1, 112, 112, 3]), output);

      // Normalize the embedding
      final embedding = output[0];

      return embedding;
    } catch (e) {
      debugPrint("Embedding extraction error: $e");
      return null;
    }
  }

  FaceRecognitionResult _recognizedFace(List<double> embedding) {
    double minDistance = double.infinity;
    FaceModel? closestFace;

    for (final knownFace in _knownFaces) {
      final distance = _cosineDistance(embedding, knownFace.embedding);
      if (distance < minDistance) {
        minDistance = distance;
        closestFace = knownFace;
      }
      print("${knownFace.name} has distance with embedding of : $distance");
    }

    return FaceRecognitionResult(
      recognized: minDistance <= 0.6, // Proper threshold
      distance: minDistance,
      faceModel: closestFace,
      embedding: embedding,
    );
  }

  double _cosineDistance(List<double> a, List<double> b) {
    double sum = 0.0;
    double aSumSq = 0.0;
    double bSumSq = 0.0;

    for (int i = 0; i < a.length; i++) {
      sum += a[i] * b[i];
      aSumSq += a[i] * a[i];
      bSumSq += b[i] * b[i];
    }

    final magnitude = sqrt(aSumSq) * sqrt(bSumSq);
    return magnitude == 0 ? 1.0 : 1.0 - (sum / magnitude);
  }

  void _showRegistrationDialog() {
    final nameController = TextEditingController();

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text("Register New Face"),
            content: TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Name"),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
              TextButton(
                onPressed: () {
                  if (nameController.text.isNotEmpty &&
                      _recognitionResults.isNotEmpty) {
                    _registerNewFace(
                      nameController.text,
                      _recognitionResults.first.embedding,
                    );
                    Navigator.pop(context);
                  }
                },
                child: const Text("Save"),
              ),
            ],
          ),
    );
  }

  void _showKnownFacesDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text("Known Faces"),
            content:
                _knownFaces.isEmpty
                    ? const Text("No faces registered yet")
                    : Column(
                      mainAxisSize: MainAxisSize.min,
                      children:
                          _knownFaces.map((face) {
                            return ListTile(
                              title: Text(face.name),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete),
                                onPressed:
                                    () => setState(
                                      () => _knownFaces.remove(face),
                                    ),
                              ),
                            );
                          }).toList(),
                    ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Close"),
              ),
            ],
          ),
    );
  }

  void _registerNewFace(String name, List<double> embedding) {
    setState(() {
      _knownFaces.add(FaceModel(name, embedding));
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_controller == null || !_controller!.value.isInitialized) return;
    if (state == AppLifecycleState.inactive) {
      _controller!.stopImageStream();
    } else if (state == AppLifecycleState.resumed) {
      _controller!.startImageStream(_performFaceDetection);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    _faceDetector.close();
    _interpreter.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isCameraInitialized || _controller == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: const Color.fromRGBO(255, 255, 255, 1),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Camera Preview
          Center(
            child: AspectRatio(
              aspectRatio: _controller!.value.aspectRatio,
              child: Stack(
                children: [
                  Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()..scale(1.0, 1.0),
                    child: CameraPreview(_controller!),
                  ),
                  if (!_processingEnabled)
                    Positioned(
                      top: 10,
                      left: 0,
                      right: 0,
                      child: Container(
                        color: Colors.red.withOpacity(0.7),
                        padding: const EdgeInsets.all(8),
                        child: const Text(
                          "Processing paused due to errors",
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Recognition Results
          _buildRecognitionResults(),
        ],
      ),
      floatingActionButton: Center(
        child: Row(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            FloatingActionButton(
              onPressed: _showRegistrationDialog,
              child: const Icon(Icons.add),
            ),
            FloatingActionButton(
              onPressed: _showKnownFacesDialog,
              child: const Icon(Icons.people),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecognitionResults() {
    if (_recognitionResults.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Column(
            children:
                _recognitionResults.map((result) {
                  final confidence = (1 - result.distance).clamp(0.0, 1.0);
                  return Card(
                    color:
                        result.recognized
                            ? Colors.green.withOpacity(0.7)
                            : Colors.red.withOpacity(0.7),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child:
                          result.recognized
                              ? Text(
                                "${result.faceModel?.name ?? 'Unknown'} (${(confidence * 100).toStringAsFixed(1)}%)",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              )
                              : const Text(
                                "Unknown Face",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                    ),
                  );
                }).toList(),
          ),
          if (_resizedFaceBytes != null)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  const Text(
                    "Resized Face Preview (112x112)",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Image.memory(_resizedFaceBytes!, width: 112, height: 112),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
