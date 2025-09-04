import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:work_app/modules/work_abroad/models/user_model.dart';
import '../../services/profile_image_services.dart'; // ✅

void showProfileImageModal(BuildContext context, WidgetRef ref, UserModel user) {
  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (_) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Profile Image',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(),

            ListTile(
              leading: const Icon(Icons.upload_file),
              title: const Text('Upload New Image'),
              onTap: () async {
                Navigator.pop(context);
                await uploadProfileImage(context, ref); // ✅ Upload
              },
            ),

            ListTile(
              leading: const Icon(Icons.refresh),
              title: const Text('Change Image'),
              onTap: () async {
                Navigator.pop(context);
                await uploadProfileImage(context, ref); // ✅ Same logic
              },
            ),

            if (user.profileImage != null)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Delete Image'),
                textColor: Colors.red,
                onTap: () async {
                  Navigator.pop(context);
                  await deleteProfileImage(context, ref); // ✅ Delete
                },
              ),
          ],
        ),
      );
    },
  );
}
