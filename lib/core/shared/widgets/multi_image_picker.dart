// lib/core/shared/widgets/multi_image_picker.dart

import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class MultiImagePicker extends StatefulWidget {
  final List<String> images;
  final Function(List<String>) onImagesChanged;
  final int maxImages;
  final int minImages;
  final String label;
  final IconData icon;
  final bool isRequired;
  final String? errorText;

  const MultiImagePicker({
    super.key,
    required this.images,
    required this.onImagesChanged,
    this.maxImages = 5,
    this.minImages = 1,
    this.label = 'Profile Photos',
    this.icon = Icons.photo_library,
    this.isRequired = false,
    this.errorText,
  });

  @override
  State<MultiImagePicker> createState() => _MultiImagePickerState();
}

class _MultiImagePickerState extends State<MultiImagePicker> {
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImages() async {
    final List<XFile>? pickedImages = await _picker.pickMultiImage();

    if (pickedImages != null && pickedImages.isNotEmpty) {
      final remainingSlots = widget.maxImages - widget.images.length;
      final imagesToAdd = pickedImages.take(remainingSlots).toList();

      final List<String> newImages = [...widget.images];
      for (var image in imagesToAdd) {
        final bytes = await File(image.path).readAsBytes();
        newImages.add(base64Encode(bytes));
      }

      widget.onImagesChanged(newImages);
    }
  }

  Future<void> _takePhoto() async {
    final XFile? photo = await _picker.pickImage(source: ImageSource.camera);

    if (photo != null && widget.images.length < widget.maxImages) {
      final bytes = await File(photo.path).readAsBytes();
      final newImages = [...widget.images, base64Encode(bytes)];
      widget.onImagesChanged(newImages);
    }
  }

  void _removeImage(int index) {
    final newImages = [...widget.images];
    newImages.removeAt(index);
    widget.onImagesChanged(newImages);
  }

  @override
  Widget build(BuildContext context) {
    final remainingRequired = widget.minImages - widget.images.length;
    final isMinMet = widget.images.length >= widget.minImages;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(widget.icon, size: 20, color: Colors.green[700]),
            const SizedBox(width: 8),
            Text(
              widget.label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey[800],
                fontSize: 14,
              ),
            ),
            if (widget.isRequired)
              const Text(
                ' *',
                style:
                    TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
              ),
            const Spacer(),
            Text(
              '${widget.images.length}/${widget.maxImages}',
              style: TextStyle(
                color: widget.images.length >= widget.minImages
                    ? Colors.green[700]
                    : Colors.orange[700],
                fontWeight: widget.images.length >= widget.minImages
                    ? FontWeight.normal
                    : FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Show requirement info
        Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isMinMet ? Colors.green[50] : Colors.orange[50],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(
                isMinMet ? Icons.check_circle : Icons.info_outline,
                size: 16,
                color: isMinMet ? Colors.green[700] : Colors.orange[700],
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isMinMet
                      ? '✓ Minimum ${widget.minImages} photo${widget.minImages > 1 ? 's' : ''} requirement met'
                      : '⚠️ ${remainingRequired} more photo${remainingRequired > 1 ? 's' : ''} required (Minimum ${widget.minImages})',
                  style: TextStyle(
                    fontSize: 12,
                    color: isMinMet ? Colors.green[700] : Colors.orange[700],
                    fontWeight: isMinMet ? FontWeight.normal : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),

        if (widget.images.isEmpty)
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: _pickImages,
                  child: Container(
                    height: 100,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(10),
                      color: Colors.grey[50],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.photo_library,
                            size: 40, color: Colors.grey[400]),
                        const SizedBox(height: 8),
                        Text(
                          'Gallery',
                          style: TextStyle(color: Colors.grey[500]),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: _takePhoto,
                  child: Container(
                    height: 100,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(10),
                      color: Colors.grey[50],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.camera_alt,
                            size: 40, color: Colors.grey[400]),
                        const SizedBox(height: 8),
                        Text(
                          'Camera',
                          style: TextStyle(color: Colors.grey[500]),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          )
        else
          Column(
            children: [
              SizedBox(
                height: 120,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: widget.images.length +
                      (widget.images.length < widget.maxImages ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == widget.images.length) {
                      return GestureDetector(
                        onTap: _pickImages,
                        child: Container(
                          width: 100,
                          height: 100,
                          margin: const EdgeInsets.only(right: 10),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.green[300]!),
                            borderRadius: BorderRadius.circular(10),
                            color: Colors.green[50],
                          ),
                          child: const Center(
                            child: Icon(Icons.add, color: Colors.green),
                          ),
                        ),
                      );
                    }

                    return Stack(
                      children: [
                        Container(
                          width: 100,
                          height: 100,
                          margin: const EdgeInsets.only(right: 10),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            image: DecorationImage(
                              image: MemoryImage(
                                  base64Decode(widget.images[index])),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Positioned(
                          top: 0,
                          right: 10,
                          child: GestureDetector(
                            onTap: () => _removeImage(index),
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              if (widget.images.length < widget.maxImages)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextButton.icon(
                          onPressed: _pickImages,
                          icon: const Icon(Icons.add_photo_alternate),
                          label: const Text('Add from Gallery'),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.green[700],
                          ),
                        ),
                      ),
                      Expanded(
                        child: TextButton.icon(
                          onPressed: _takePhoto,
                          icon: const Icon(Icons.camera_alt),
                          label: const Text('Take Photo'),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.green[700],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),

        if (widget.errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              widget.errorText!,
              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
      ],
    );
  }
}
