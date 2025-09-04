import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:auto_size_text/auto_size_text.dart'; // Import auto_size_text
import '../../utils/responsive_utils.dart';
import 'package:intro/intro.dart'; // Import intro package

class ScrollableCards extends StatelessWidget {
  final IntroController introController;

  const ScrollableCards({super.key, required this.introController});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> cardInfo = [
      {'icon': LucideIcons.clipboardList, 'text': 'Timesheet'},
      {'icon': LucideIcons.mail, 'text': 'Engagement Letter'},
      {'icon': LucideIcons.checkSquare, 'text': 'Shortlist Letter'},
      {'icon': LucideIcons.checkSquare, 'text': 'Validation Slip'},
      {'icon': LucideIcons.fileText, 'text': 'View PDF'},
    ];

    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: ResponsiveUtils.responsiveHeight(context, 5),
        ),
        child: SizedBox(
          height: ResponsiveUtils.responsiveHeight(context, 10),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(
                cardInfo.length,
                    (index) => Padding(
                  padding: EdgeInsets.only(
                    left: index == 0
                        ? ResponsiveUtils.responsiveWidth(context, 3)
                        : ResponsiveUtils.responsiveWidth(context, 1),
                    right: ResponsiveUtils.responsiveWidth(context, 2),
                  ),
                  child: IntroStepTarget(
                    step: index + 3, // Ensure unique step for each card
                    controller: introController,
                    cardContents: TextSpan(
                      text: 'This is a scrollable card: ${cardInfo[index]['text']}.',
                    ),
                    child: _buildScrollableCard(context, index, cardInfo),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildScrollableCard(BuildContext context, int index, List<Map<String, dynamic>> cardInfo) {
    return GestureDetector(
      onTap: () {
        // Handle card taps
      },
      child: Container(
        width: ResponsiveUtils.responsiveWidth(context, 40),
        height: ResponsiveUtils.responsiveHeight(context, 15),
        decoration: BoxDecoration(
          color: const Color(0xFFFDF5E6),
          borderRadius: BorderRadius.circular(ResponsiveUtils.responsiveWidth(context, 5)),
          border: Border.all(color: Colors.grey.shade300, width: 1),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: ResponsiveUtils.responsiveWidth(context, 3),
            vertical: ResponsiveUtils.responsiveHeight(context, 2),
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: const Color(0xFFFFF8AF),
                child: Icon(cardInfo[index]['icon'], color: const Color(0xFFEF3340)),
              ),
              SizedBox(width: ResponsiveUtils.responsiveWidth(context, 2)),
              Expanded(
                child: AutoSizeText(
                  cardInfo[index]['text'],
                  style: TextStyle(
                    fontSize: ResponsiveUtils.responsiveWidth(context, 4),
                    color: Colors.black,
                  ),
                  maxLines: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
