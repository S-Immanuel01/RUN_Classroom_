import 'dart:math';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:students_app/data/constants/colours.dart';
import 'package:students_app/data/repository/student_db_repo_impl.dart';
import 'package:students_app/domain/model/student.dart';
import 'package:students_app/ui/pages/authentication/registeration_details_page.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;

class RegisterFacePage extends StatefulWidget {
  const RegisterFacePage({super.key});

  @override
  State<RegisterFacePage> createState() => _RegisterFacePageState();
}

class _RegisterFacePageState extends State<RegisterFacePage>
    with WidgetsBindingObserver {
  CameraController? _controller;
  late FaceDetector _faceDetector;
  bool _isBusy = false;
  bool _isCameraInitialized = false;
  late Interpreter _interpreter;
  bool _processingEnabled = true;
  int _frameCount = 0;
  Uint8List? _resizedFaceBytes;
  List<Uint8List>? allFaceBytes;
  List<List<double>> allEmbeddings = [];
  final ScrollController _scrollController = ScrollController();
  StudentDbRepoImpl repoImpl = StudentDbRepoImpl();
  bool loading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadModel();
    _initializeFaceDetector();
    _initializeCamera();
  }

  void _scrollDown() {
    final totalNumberOfItemInList = 7;
    final currentPosition = _scrollController.position.pixels;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final itemWidth = maxScroll / totalNumberOfItemInList;
    final nextPosition = currentPosition + itemWidth;

    _scrollController.animateTo(
      nextPosition.clamp(0.0, maxScroll),
      duration: Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _initializeFaceDetector() {
    _faceDetector = FaceDetector(
      options: FaceDetectorOptions(
        performanceMode: FaceDetectorMode.accurate,
        enableContours: false,
        enableClassification: false,
        enableLandmarks: false,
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
        ResolutionPreset.veryHigh,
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
    if (_isBusy ||
        !_processingEnabled ||
        !mounted ||
        _controller == null ||
        allEmbeddings.length >= 7) {
      return;
    }
    _isBusy = true;

    try {
      // Process only every 100 frame
      if (_frameCount++ % 100 != 0) {
        _isBusy = false;
        return;
      }

      // Create input image for face detection
      final inputImage = _createInputImage(image);
      final faces = await _faceDetector.processImage(inputImage);

      if (kDebugMode) {
        print("found ${faces.length} faces");
      }
      if (faces.isEmpty) {
        _isBusy = false;
        return;
      }

      // Convert entire image once per frame
      final rgbImage = _convertYUV420toImage(image);

      // Process only the first face (main face) for performance
      final face = faces.first;
      final croppedImage = _croppedAndResized(face, rgbImage);

      if (croppedImage != null && croppedImage.width > 0) {
        final pngBytes = Uint8List.fromList(img.encodePng(croppedImage));
        if (mounted) {
          List<Uint8List> fake = allFaceBytes ?? [];
          _resizedFaceBytes = pngBytes;
          fake.add(_resizedFaceBytes!);
          setState(() {
            allFaceBytes = fake.cast<Uint8List>();
          });
        }
        final embedding = _getFaceEmbedding(croppedImage);
        if (embedding != null) {
          _scrollDown();
          allEmbeddings.add(embedding);
        }
      }

      if (mounted) {
        if (kDebugMode) {
          print("found ${faces.length} faces");
        }
      }
    } catch (e, stack) {
      debugPrint("Face processing error: $e");
      debugPrint("Stack trace: $stack");

      setState(() => _processingEnabled = false);
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _processingEnabled = true);
      });
    } finally {
      _isBusy = false;
      // scroll to the end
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
      final rotated = img.copyRotate(image, angle: -90);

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

        if (uvIndex >= uBuffer.length || uvIndex + 1 >= vBuffer.length) {
          continue;
        }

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

  /// it is used to Normalize the embedding output
  List<double> l2Normalize(List<double> vector) {
    double norm = vector.fold(0, (sum, val) => sum + val * val);
    norm = sqrt(norm);
    return norm == 0 ? vector : vector.map((e) => e / norm).toList();
  }

  List<double>? _getFaceEmbedding(img.Image image) {
    if (kDebugMode) {
      print("getting face embedding");
    }
    try {
      var input = Float32List(1 * 112 * 112 * 3);
      // final pixelData = image.getBytes(order: img.ChannelOrder.rgb);

      for (int i = 0; i < 112 * 112; i++) {
        // final pixelIndex = i * 3;
        // input[i] = pixelData[pixelIndex] / 255.0;
        // input[i + 112 * 112] = pixelData[pixelIndex + 1] / 255.0;
        // input[i + 2 * 112 * 112] = pixelData[pixelIndex + 2] / 255.0;

        final pixel = image.getPixel(i % 112, i ~/ 112);
        input[i] = (pixel.r - 128) / 128.0;
        input[i + 112 * 112] = (pixel.g - 128) / 128.0;
        input[i + 2 * 112 * 112] = (pixel.b - 128) / 128.0;
      }
      var output = List.filled(192, 0.0).reshape([1, 192]);

      _interpreter.run(input.reshape([1, 112, 112, 3]), output);

      final embedding = output[0];
      return l2Normalize(embedding);
    } catch (e) {
      debugPrint("Embedding extraction error: $e");
      return null;
    }
  }

  Future<void> submitFaceDetails(Student details) async {
    setState(() {
      loading = true;
    });
    try {
      await repoImpl.uploadStudentDetails(
        Student(
          name: details.name,
          embeddings: allEmbeddings,
          department: details.department,
          faculty: details.faculty,
          level: details.level,
          matriculationNumber: details.matriculationNumber,
        ),
      );

      Navigator.pushReplacementNamed(context, '/');
    } catch (e) {
      setState(() {
        loading = false;
      });
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  void submitFaceDetailsTest() {
    TextEditingController controller = TextEditingController();
    showDialog(
      context: context,
      builder: ((context) {
        return AlertDialog(
          content: TextField(
            controller: controller,
            decoration: InputDecoration(label: Text("name")),
            onChanged: (value) => setState(() => controller.text = value),
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                repoImpl.uploadStudentDetails(
                  Student(
                    name: controller.text.trim(),
                    embeddings: allEmbeddings,
                  ),
                );
                Navigator.pop(context);
              },
              child: Text("Done"),
            ),
          ],
        );
      }),
    );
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
    final Student _details =
        ModalRoute.of(context)!.settings.arguments as Student;
    return Scaffold(
      backgroundColor: const Color.fromRGBO(255, 255, 255, 1),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Face Registeration",
                    style: TextStyle(
                      color: Colours.primary,
                      fontSize: 30,
                      fontFamily: 'poppins',
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  // Camera Preview
                  Center(
                    child: SizedBox(
                      height:
                          _controller!.value.previewSize!.height *
                          _controller!.value.aspectRatio *
                          .25,
                      width:
                          _controller!.value.previewSize!.height *
                          _controller!.value.aspectRatio *
                          .2,
                      child: Stack(
                        alignment: Alignment.center,
                        fit: StackFit.expand,
                        children: [
                          CameraPreview(_controller!),
                          Image.asset(
                            'assets/images/face-pos.png',
                            fit: BoxFit.cover,
                          ),
                        ],
                      ),
                    ),
                  ),

                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    controller: _scrollController,
                    child: Row(
                      children: [
                        if (allEmbeddings.isNotEmpty)
                          Row(
                            children:
                                allFaceBytes!.map((faceByte) {
                                  return Image.memory(
                                    faceByte,
                                    width: 112,
                                    height: 112,
                                  );
                                }).toList(),
                          ),

                        Row(
                          children: List.generate(7 - allEmbeddings.length, (
                            index,
                          ) {
                            index += allEmbeddings.length;
                            return AnimatedContainer(
                              duration: Duration(milliseconds: 1000),
                              height:
                                  (index - allEmbeddings.length) == 0
                                      ? 100
                                      : 112,
                              width: 112,
                              decoration: BoxDecoration(
                                color: Colors.grey,
                                border:
                                    (index - allEmbeddings.length) == 0
                                        ? Border.all(
                                          color: Colors.black,
                                          width: 2,
                                        )
                                        : Border.all(width: 0),
                              ),
                              child: Center(
                                child: CircleAvatar(
                                  child: Text("${index + 1}"),
                                ),
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  ),

                  Spacer(),
                  Center(
                    child: Column(
                      children: [
                        MaterialButton(
                          onPressed: () {
                            if (allEmbeddings.length >= 7) {
                              // repoImpl.uploadStudentDetails(
                              //   Student(
                              //     name:
                              //         FirebaseAuth
                              //             .instance
                              //             .currentUser!
                              //             .displayName!,
                              //     embeddings: allEmbeddings,
                              //   ),
                              // );

                              submitFaceDetails(_details);
                            }
                          },
                          color:
                              allEmbeddings.length >= 7
                                  ? Colours.primary
                                  : Colors.grey,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),

                          child: Text(
                            "Done",
                            style: TextStyle(
                              color: Colors.white,
                              fontFamily: 'poppins',
                            ),
                          ),
                        ),
                        SizedBox(height: 80),
                        Divider(color: Colors.grey.shade300),
                        SizedBox(height: 10),
                        Text(
                          "To Ensure accurate and Stress free recognition in class try register as many sides of your face as possible",
                          style: TextStyle(
                            fontFamily: 'poppins',
                            color: Colors.grey.shade400,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (loading)
                AbsorbPointer(
                  child: Center(child: CircularProgressIndicator()),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
