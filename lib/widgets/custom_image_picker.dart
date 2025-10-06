import 'dart:typed_data';

import 'package:app_conectados/widgets/custom_popup_alert.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

typedef ImageSelectedCallback = void Function(XFile file, Uint8List bytes);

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

  Future<void> _pickImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
      );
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
      CustomPopupAlert.info("Erro ao selecionar imagem: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(32),
      child: InkWell(
        onTap: widget.enabled ? _pickImage : null,
        child: Container(
          decoration: BoxDecoration(border: Border.all(color: Colors.grey)),
          width: MediaQuery.of(context).size.width,
          height: widget.height,
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: ClipRRect(
              child: (_imageFile != null)
                  ? Image.network(_imageFile!.path)
                  : widget.initialValue != null
                  ? Image.network(widget.initialValue!)
                  : const Icon(Icons.image_not_supported_outlined, size: 48),
            ),
          ),
        ),
      ),
    );
  }
}
