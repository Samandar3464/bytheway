import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

abstract interface class PhotoPicker {
  /// Rasm fayli yo'li, foydalanuvchi bekor qilsa `null`.
  Future<String?> pick({required bool fromCamera});
}

class DevicePhotoPicker implements PhotoPicker {
  final _picker = ImagePicker();

  /// Rasm kichraytiriladi: server 5 MB dan katta faylni qabul qilmaydi.
  @override
  Future<String?> pick({required bool fromCamera}) async {
    final photo = await _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 2000,
      maxHeight: 2000,
      imageQuality: 85,
    );
    return photo?.path;
  }
}

final photoPickerProvider = Provider<PhotoPicker>((_) => DevicePhotoPicker());
