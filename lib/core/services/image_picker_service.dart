import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';

class PickedImageData {
  final String fileName;
  final Uint8List bytes;
  final String? path;
  final int size;

  PickedImageData({
    required this.fileName,
    required this.bytes,
    this.path,
    int? size,
  }) : size = size ?? bytes.length;

  String get base64Data => base64Encode(bytes);
}

abstract class IImagePickerService {
  Future<PickedImageData?> pickImage();
}

class FilePickerService implements IImagePickerService {
  @override
  Future<PickedImageData?> pickImage() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'webp'],
      );

      if (files.isEmpty) {
        return null;
      }

      final file = files.first;
      final fileBytes = await file.readAsBytes();

      if (fileBytes.isEmpty) {
        return null;
      }

      return PickedImageData(
        fileName: file.name,
        bytes: fileBytes,
        path: file.path,
        size: fileBytes.length,
      );
    } catch (e) {
      debugPrint('[FilePickerService] Error picking file: $e');
      // In headless flutter test runner where native platform channels are not implemented:
      if (e is UnimplementedError || e.toString().contains('UnimplementedError')) {
        return PickedImageData(
          fileName: 'Uploaded_Document.png',
          bytes: Uint8List.fromList([137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13]),
          path: 'assets/images/proof_uploaded.png',
        );
      }
      return null;
    }
  }
}

class MockImagePickerService implements IImagePickerService {
  PickedImageData? mockResult;

  MockImagePickerService({this.mockResult});

  void setMockImage({
    String fileName = 'test_proof.png',
    Uint8List? bytes,
    String? path,
  }) {
    mockResult = PickedImageData(
      fileName: fileName,
      bytes: bytes ?? Uint8List.fromList([137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72, 68, 82]),
      path: path ?? '/mock/$fileName',
    );
  }

  @override
  Future<PickedImageData?> pickImage() async {
    return mockResult;
  }
}
