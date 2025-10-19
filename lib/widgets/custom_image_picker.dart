import 'dart:typed_data';

import 'package:app_conectados/widgets/custom_popup_alert.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

typedef ImageSelectedCallback = void Function(XFile file, Uint8List bytes);

enum ImageSourceType { camera, gallery }

class CustomImagePicker extends StatefulWidget {
  const CustomImagePicker({
    super.key,
    this.height = 200,
    this.enabled = true,
    this.onImageSelected,
    this.initialValue,
  });

  final ImageSelectedCallback? onImageSelected;
  final double height;
  final bool enabled;
  final String? initialValue;

  @override
  State<CustomImagePicker> createState() => _CustomImagePickerState();
}

class _CustomImagePickerState extends State<CustomImagePicker> {
  XFile? _imageFile;
  final ImagePicker _picker = ImagePicker();
  Uint8List? _imageBytes;

  void _showImageSourceSelection() {
    if (!widget.enabled) return;
    bool isDesktopWeb = MediaQuery.of(context).size.width > 600;
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!isDesktopWeb)
                ListTile(
                  leading: const Icon(Icons.camera_alt),
                  title: const Text('Câmera'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSourceType.camera);
                  },
                ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Galeria'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSourceType.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickImage(ImageSourceType sourceType) async {
    ImageSource source;
    switch (sourceType) {
      case ImageSourceType.camera:
        source = ImageSource.camera;
        break;
      case ImageSourceType.gallery:
        source = ImageSource.gallery;
        break;
    }

    try {
      final XFile? pickedFile = await _picker.pickImage(source: source);
      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          _imageFile = pickedFile;
          _imageBytes = bytes;
        });
        if (widget.onImageSelected != null) {
          widget.onImageSelected!(_imageFile!, _imageBytes!);
        }
      }
    } catch (e) {
      if (context.mounted) {
        CustomPopupAlert.info("Erro ao selecionar imagem: $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget content;
    if (_imageBytes != null) {
      content = Image.memory(_imageBytes!, fit: BoxFit.cover);
    } else if (widget.initialValue != null) {
      content = Image.network(
        widget.initialValue!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return const Icon(Icons.image_not_supported_outlined, size: 48);
        },
      );
    } else {
      content = const Icon(Icons.image_not_supported_outlined, size: 48);
    }
    return Padding(
      padding: const EdgeInsets.all(32),
      child: InkWell(
        onTap: widget.enabled ? _showImageSourceSelection : null,
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(8),
          ),
          width: MediaQuery.of(context).size.width,
          height: widget.height,
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}
