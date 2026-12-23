import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

abstract interface class PhotoPicker {
  /// Rasm fayli yo'li, foydalanuvchi bekor qilsa `null`.
  /// Uzun tomoni [maxSide] pikseldan oshsa, rasm kichraytiriladi.
  Future<String?> pick({required bool fromCamera, required double maxSide});
}

class DevicePhotoPicker implements PhotoPicker {
  final _picker = ImagePicker();

  @override
  Future<String?> pick({
    required bool fromCamera,
    required double maxSide,
  }) async {
    final photo = await _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: maxSide,
      maxHeight: maxSide,
      imageQuality: 85,
    );
    return photo?.path;
  }
}

final photoPickerProvider = Provider<PhotoPicker>((_) => DevicePhotoPicker());
