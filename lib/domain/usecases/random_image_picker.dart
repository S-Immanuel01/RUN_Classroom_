import 'dart:math';

class RandomImagePicker {
  final List<String> _images;
  final List<String> _usedImages = [];
  final Random _random = Random();

  RandomImagePicker({required List<String> images}) : _images = images;

  String? pickRandomImage() {
    if (_images.isEmpty) {
      return null; // No images available
    }

    // Reset used images if all have been picked
    if (_usedImages.length == _images.length) {
      _usedImages.clear();
    }

    // Get available images (not yet used)
    final availableImages =
        _images.where((image) => !_usedImages.contains(image)).toList();

    if (availableImages.isEmpty) {
      return null; // Safety check
    }

    // Pick a random image from available ones
    final index = _random.nextInt(availableImages.length);
    final selectedImage = availableImages[index];

    // Mark as used
    _usedImages.add(selectedImage);

    return selectedImage;
  }

  // Original method for general random number picking
  int pickRandomNumber({required int range}) {
    return _random.nextInt(range);
  }

  // Get the number of remaining images
  int get remainingImages => _images.length - _usedImages.length;

  // Reset the used images list to start over
  void reset() {
    _usedImages.clear();
  }
}
