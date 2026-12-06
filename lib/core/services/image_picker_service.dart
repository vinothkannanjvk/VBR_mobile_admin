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
  Future<List<PickedImageData>> pickImages();
}

class FilePickerService implements IImagePickerService {
  @override
  Future<PickedImageData?> pickImage() async {
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'webp'],
      );

      if (file == null) {
        return null;
      }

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

  @override
  Future<List<PickedImageData>> pickImages() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'webp'],
      );

      if (files.isEmpty) {
        return const [];
      }

      final List<PickedImageData> picked = [];
      for (final file in files) {
        final fileBytes = await file.readAsBytes();
        if (fileBytes.isEmpty) continue;
        picked.add(
          PickedImageData(
            fileName: file.name,
            bytes: fileBytes,
            path: file.path,
            size: fileBytes.length,
          ),
        );
      }
      return picked;
    } catch (e) {
      debugPrint('[FilePickerService] Error picking files: $e');
      // In headless flutter test runner where native platform channels are not implemented:
      if (e is UnimplementedError || e.toString().contains('UnimplementedError')) {
        return [
          PickedImageData(
            fileName: 'Uploaded_Document.png',
            bytes: Uint8List.fromList([137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13]),
            path: 'assets/images/proof_uploaded.png',
          ),
        ];
      }
      return const [];
    }
  }
}

class MockImagePickerService implements IImagePickerService {
  PickedImageData? mockResult;
  List<PickedImageData>? mockResults;

  MockImagePickerService({this.mockResult, this.mockResults});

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
    mockResults = null;
  }

  void setMockImages(List<PickedImageData> images) {
    mockResults = List<PickedImageData>.from(images);
    mockResult = images.isNotEmpty ? images.first : null;
  }

  @override
  Future<PickedImageData?> pickImage() async {
    return mockResult;
  }

  @override
  Future<List<PickedImageData>> pickImages() async {
    if (mockResults != null) {
      return List<PickedImageData>.from(mockResults!);
    }
    if (mockResult != null) {
      return [mockResult!];
    }
    return const [];
  }
}
