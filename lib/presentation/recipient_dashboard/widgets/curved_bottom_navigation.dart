import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class CurvedBottomNavigation extends StatefulWidget {
  final int currentIndex;
  final Function(int) onTap;

  const CurvedBottomNavigation({
    Key? key,
    required this.currentIndex,
    required this.onTap, required List<Icon> items,
  }) : super(key: key);

  @override
  State<CurvedBottomNavigation> createState() => _CurvedBottomNavigationState();
}

class _CurvedBottomNavigationState extends State<CurvedBottomNavigation>
    with TickerProviderStateMixin {
  late List<AnimationController> _animationControllers;
  late List<Animation<double>> _animations;

  // নেভিগেশন আইটেমগুলো নতুন ক্রম এবং আইকন সহ আপডেট করা হয়েছে
  final List<Map<String, dynamic>> _navItems = [
    {'icon': 'home', 'label': 'Home'},
    {'icon': 'map', 'label': 'Map'},
    {'icon': 'favorite', 'label': 'Find Donors'}, // 'love' আইকনের জন্য 'favorite'
    {'icon': 'person', 'label': 'Profile'},
    {'icon': 'settings', 'label': 'Settings'}, // সেটিংস আইটেম যোগ করা হয়েছে
  ];

  @override
  void initState() {
    super.initState();
    _animationControllers = List.generate(
      _navItems.length,
          (index) => AnimationController(
        duration: const Duration(milliseconds: 200),
        vsync: this,
      ),
    );

    _animations = _animationControllers.map((controller) {
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: controller, curve: Curves.easeInOut),
      );
    }).toList();

    // Animate the initially selected item
    _animationControllers[widget.currentIndex].forward();
  }

  @override
  void dispose() {
    for (var controller in _animationControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  void didUpdateWidget(CurvedBottomNavigation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      _animationControllers[oldWidget.currentIndex].reverse();
      _animationControllers[widget.currentIndex].forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    // final isDark = Theme.of(context).brightness == Brightness.dark; // ছবির লেআউটে ডার্ক মোড নেই

    return Container(
      height: 10.h, // ছবির মতো উচ্চতা কমানো হয়েছে
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.primaryColor, // ছবির মতো গাঢ় লাল ব্যাকগ্রাউন্ড
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(8.w), // ছবির মতো গোলাকার কোণা
          topRight: Radius.circular(8.w),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3), // ছবির মতো শ্যাডো
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround, // spaceEvenly এর পরিবর্তে spaceAround
        children: List.generate(_navItems.length, (index) {
          return _buildNavItem(context, index);
        }),
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, int index) {
    final isSelected = widget.currentIndex == index;
    final item = _navItems[index];

    return GestureDetector(
      onTap: () => widget.onTap(index),
      child: AnimatedContainer( // অ্যানিমেটেড কন্টেইনার ব্যবহার করা হয়েছে পিল শেপের জন্য
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h), // পিলের প্যাডিং
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.white.withOpacity(0.2) // নির্বাচিত হলে হালকা সাদা পিল
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10.w), // পিলের মতো গোলাকার
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomIconWidget(
              iconName: item['icon'],
              color: Colors.white, // আইকন সাদা
              size: 24,
            ),
            SizedBox(height: 0.5.h),
            Text(
              item['label'],
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Colors.white, // টেক্সট সাদা
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
