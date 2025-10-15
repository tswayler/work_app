// lib/modules/work_abroad/presentation/widgets/work_abroad_banner.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:countup/countup.dart';
import 'package:shimmer/shimmer.dart';

import '../../providers/work_abroad_jobs_provider.dart';

class WorkAbroadBanner extends ConsumerWidget {
  const WorkAbroadBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    final asyncJobs = ref.watch(workAbroadJobsProvider);

    return asyncJobs.when(
      loading: () => _buildShimmerBanner(context),
      error: (e, st) => _buildBanner(
        context,
        isDarkMode,
        0,
        hasError: true,
      ),
      data: (resp) {
        // Adjust to your API response shape; based on your other code:
        // resp.data.jobs is a List<WorkAbroadJobModel>
        final count = resp.data.jobs.length;
        return _buildBanner(context, isDarkMode, count, hasError: false);
      },
    );
  }

  Widget _buildBanner(
      BuildContext context,
      bool isDarkMode,
      int jobCount, {
        required bool hasError,
      }) {
    final scheme = Theme.of(context).colorScheme;

    return AnimationConfiguration.staggeredList(
      position: 0,
      duration: const Duration(milliseconds: 375),
      child: ScaleAnimation(
        child: FadeInAnimation(
          child: Container(
            width: double.infinity,
            margin: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
            padding: EdgeInsets.all(16.r),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12.r),
              color: isDarkMode ? scheme.surface : const Color(0xFFB2E2F9),
            ),
            child: Stack(
              children: [
                // 📸 Background half with gradient + image
                Positioned(
                  right: 0,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: MediaQuery.of(context).size.width / 2,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          Colors.blue.withOpacity(0.4),
                        ],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      image: const DecorationImage(
                        image: AssetImage('assets/images/card_image3.png'),
                        fit: BoxFit.cover,
                      ),
                      borderRadius: BorderRadius.only(
                        topRight: Radius.circular(12.r),
                        bottomRight: Radius.circular(12.r),
                      ),
                    ),
                  ),
                ),

                // 📝 Text and counter
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Work Abroad Jobs",
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1565C0),
                      ),
                    ),
                    SizedBox(height: 5.h),
                    Countup(
                      begin: 0,
                      end: jobCount.toDouble(),
                      duration: const Duration(seconds: 2),
                      separator: ',',
                      style: TextStyle(
                        fontSize: 26.sp,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    if (hasError)
                      Padding(
                        padding: EdgeInsets.only(top: 8.h),
                        child: Text(
                          "Couldn't fetch jobs.",
                          style: TextStyle(
                            color: Colors.redAccent,
                            fontSize: 12.sp,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildShimmerBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
      height: 110.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
        color: Colors.grey[300],
      ),
      child: Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Padding(
                padding: EdgeInsets.all(16.r),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(height: 14.h, width: 120.w, color: Colors.white),
                    SizedBox(height: 8.h),
                    Container(height: 24.h, width: 80.w, color: Colors.white),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 1,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(12.r),
                    bottomRight: Radius.circular(12.r),
                  ),
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
