import 'package:flutter/material.dart';

class JobDescriptionAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;

  const JobDescriptionAppBar({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: colorScheme.primary, // Uses JobCenterTheme if wrapped
      elevation: 0,
      flexibleSpace: Padding(
        padding: const EdgeInsets.only(left: 16, right: 16, top: 50),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Back Button
            Row(
              children: [
                Container(
                  height: 50,
                  width: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colorScheme.onPrimary.withOpacity(0.15),
                  ),
                  child: IconButton(
                    icon: Icon(
                      Icons.arrow_back,
                      color: colorScheme.onPrimary, // adaptive contrast
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Screen Title
            Text(
              title,
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                fontFamily: 'Cocogoose',
                color: colorScheme.onPrimary, // adaptive contrast
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(130);
}
