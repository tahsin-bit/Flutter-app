import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';


import '../../find_donors_screen/widgets/donor_profile_card_widget.dart';
import '../../widgets/custom_icon_widget.dart'; // CustomIconWidget এর জন্য
import "../find_donors_screen/widgets/donor_profile_card_widget.dart"; // DonorProfileCardWidget এর জন্য

/// একটি আলাদা উইজেট যা "Nearby Donors" তালিকা প্রদর্শন করে।
class NearbyDonorsSection extends StatelessWidget {
  final List<Map<String, dynamic>> nearbyDonors;
  final Function(Map<String, dynamic>) onDonorTap;

  const NearbyDonorsSection({
    Key? key,
    required this.nearbyDonors,
    required this.onDonorTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final currentTheme = Theme.of(context); // বর্তমান থিম অ্যাক্সেস করা হচ্ছে

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.w),
          child: Text(
            'Nearby Donors',
            style: currentTheme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        SizedBox(height: 1.h),
        ListView.builder(
          shrinkWrap: true, // ListView কে তার কন্টেন্টের আকার নিতে সাহায্য করে
          physics: const NeverScrollableScrollPhysics(), // প্যারেন্ট স্ক্রলভিউয়ের সাথে সংঘর্ষ এড়াতে
          itemCount: nearbyDonors.length,
          itemBuilder: (context, index) {
            return Container(
              margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
              child: DonorProfileCardWidget(
                donor: nearbyDonors[index],
                onTap: () => onDonorTap(nearbyDonors[index]), onCall: () {  }, onMessage: () {  }, onCopyPhone: () {  }, // ডোনারের প্রোফাইল দেখানোর জন্য কলব্যাক
              ),
            );
          },
        ),
      ],
    );
  }
}
