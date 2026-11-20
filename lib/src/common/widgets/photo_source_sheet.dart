import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../app/theme.dart';

/// Opens photo source picker (Camera or Gallery) via standard Apple CupertinoActionSheet
Future<ImageSource?> pushPhotoSourcePicker(
  BuildContext context, {
  String title = 'Rasm manbasini tanlang',
}) {
  return showCupertinoModalPopup<ImageSource>(
    context: context,
    builder: (ctx) => CupertinoActionSheet(
      title: Text(
        title,
        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
      ),
      actions: [
        CupertinoActionSheetAction(
          onPressed: () {
            HapticFeedback.lightImpact();
            Navigator.of(ctx).pop(ImageSource.camera);
          },
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                CupertinoIcons.camera_fill,
                size: 20,
                color: AppColors.primary,
              ),
              SizedBox(width: 10),
              Text(
                'Kameradan suratga olish',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
        CupertinoActionSheetAction(
          onPressed: () {
            HapticFeedback.lightImpact();
            Navigator.of(ctx).pop(ImageSource.gallery);
          },
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                CupertinoIcons.photo_on_rectangle,
                size: 20,
                color: AppColors.primary,
              ),
              SizedBox(width: 10),
              Text(
                'Galereyadan tanlash',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ],
      cancelButton: CupertinoActionSheetAction(
        isDestructiveAction: true,
        onPressed: () => Navigator.of(ctx).pop(),
        child: const Text(
          'Bekor qilish',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    ),
  );
}
