import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class BookingModalWidget extends StatefulWidget {
  final Map<String, dynamic> doctor;
  final Function(Map<String, dynamic>) onBookingConfirmed;

  const BookingModalWidget({
    Key? key,
    required this.doctor,
    required this.onBookingConfirmed,
  }) : super(key: key);

  @override
  State<BookingModalWidget> createState() => _BookingModalWidgetState();
}

class _BookingModalWidgetState extends State<BookingModalWidget> {
  DateTime _selectedDate = DateTime.now();
  String _selectedTimeSlot = '';
  final TextEditingController _reasonController = TextEditingController();
  final TextEditingController _promoController = TextEditingController();
  String _paymentMethod = 'Card';
  bool _isPromoApplied = false;
  double _discountAmount = 0;

  @override
  void initState() {
    super.initState();
    final timeSlots = widget.doctor['timeSlots'] as List<String>? ?? [];
    if (timeSlots.isNotEmpty) {
      _selectedTimeSlot = timeSlots.first;
    }
  }

  @override
  void dispose() {
    _reasonController.dispose();
    _promoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final double originalFee = (widget.doctor['fee'] as num?)?.toDouble() ?? 0;
    final double finalFee = originalFee - _discountAmount;

    return Container(
        height: 85.h,
        decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(20))),
        child: Column(children: [
          // Handle
          Container(
              margin: EdgeInsets.symmetric(vertical: 2.h),
              width: 12.w,
              height: 0.5.h,
              decoration: BoxDecoration(
                  color: Theme.of(context).dividerColor,
                  borderRadius: BorderRadius.circular(2))),

          // Header
          Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Row(children: [
                Text('Book Appointment',
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w600)),
                const Spacer(),
                IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: CustomIconWidget(
                        iconName: 'close',
                        color: isDark
                            ? AppTheme.textSecondaryDark
                            : AppTheme.textSecondaryLight,
                        size: 6.w)),
              ])),

          Expanded(
              child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Doctor Summary Card
                        Container(
                            padding: EdgeInsets.all(4.w),
                            decoration: BoxDecoration(
                                color: isDark
                                    ? AppTheme.surfaceDark
                                    : AppTheme.surfaceLight,
                                borderRadius: BorderRadius.circular(12)),
                            child: Row(children: [
                              Container(
                                  width: 15.w,
                                  height: 15.w,
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10)),
                                  child: ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: CustomImageWidget(
                                          imageUrl: widget.doctor['image'] ?? '',
                                          width: 15.w,
                                          height: 15.w,
                                          fit: BoxFit.cover))),
                              SizedBox(width: 3.w),
                              Expanded(
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                    Text(
                                        widget.doctor['name'] ??
                                            'Unknown Doctor',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                                fontWeight: FontWeight.w600)),
                                    SizedBox(height: 0.5.h),
                                    Text(
                                        widget.doctor['specialization'] ??
                                            'General',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                                color: isDark
                                                    ? AppTheme.textSecondaryDark
                                                    : AppTheme
                                                        .textSecondaryLight)),
                                    SizedBox(height: 0.5.h),
                                    Text(
                                        widget.doctor['hospital'] ??
                                            'Unknown Hospital',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                                color: isDark
                                                    ? AppTheme.textSecondaryDark
                                                    : AppTheme
                                                        .textSecondaryLight)),
                                  ])),
                              Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 3.w, vertical: 1.h),
                                  decoration: BoxDecoration(
                                      color: isDark
                                          ? AppTheme.primaryDark
                                              .withValues(alpha: 0.2)
                                          : AppTheme.primaryLight
                                              .withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(8)),
                                  child: Text('৳${originalFee.toInt()}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                              color: isDark
                                                  ? AppTheme.primaryDark
                                                  : AppTheme.primaryLight,
                                              fontWeight: FontWeight.w600))),
                            ])),

                        SizedBox(height: 3.h),

                        // Date Selection
                        Text('Select Date',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w600)),
                        SizedBox(height: 1.h),

                        Container(
                            height: 12.h,
                            child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: 7,
                                itemBuilder: (context, index) {
                                  final date =
                                      DateTime.now().add(Duration(days: index));
                                  final isSelected =
                                      DateUtils.isSameDay(_selectedDate, date);

                                  return GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _selectedDate = date;
                                        });
                                      },
                                      child: Container(
                                          width: 20.w,
                                          margin: EdgeInsets.only(right: 3.w),
                                          decoration: BoxDecoration(
                                              color: isSelected
                                                  ? (isDark
                                                      ? AppTheme.primaryDark
                                                      : AppTheme.primaryLight)
                                                  : (isDark
                                                      ? AppTheme.surfaceDark
                                                      : AppTheme.surfaceLight),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              border: Border.all(
                                                  color: isSelected
                                                      ? (isDark
                                                          ? AppTheme.primaryDark
                                                          : AppTheme
                                                              .primaryLight)
                                                      : (isDark
                                                          ? AppTheme.dividerDark
                                                          : AppTheme
                                                              .dividerLight))),
                                          child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                    DateFormat('EEE')
                                                        .format(date),
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .bodySmall
                                                        ?.copyWith(
                                                            color: isSelected
                                                                ? Colors.white
                                                                : (isDark
                                                                    ? AppTheme
                                                                        .textSecondaryDark
                                                                    : AppTheme
                                                                        .textSecondaryLight))),
                                                SizedBox(height: 0.5.h),
                                                Text(
                                                    DateFormat('dd')
                                                        .format(date),
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .titleMedium
                                                        ?.copyWith(
                                                            color: isSelected
                                                                ? Colors.white
                                                                : Theme.of(
                                                                        context)
                                                                    .textTheme
                                                                    .bodyLarge
                                                                    ?.color,
                                                            fontWeight:
                                                                FontWeight
                                                                    .w600)),
                                                SizedBox(height: 0.5.h),
                                                Text(
                                                    DateFormat('MMM')
                                                        .format(date),
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .bodySmall
                                                        ?.copyWith(
                                                            color: isSelected
                                                                ? Colors.white
                                                                : (isDark
                                                                    ? AppTheme
                                                                        .textSecondaryDark
                                                                    : AppTheme
                                                                        .textSecondaryLight))),
                                              ])));
                                })),

                        SizedBox(height: 3.h),

                        // Time Slot Selection
                        Text('Select Time Slot',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w600)),
                        SizedBox(height: 1.h),

                        Wrap(
                            spacing: 3.w,
                            runSpacing: 1.h,
                            children:
                                (widget.doctor['timeSlots'] as List<String>? ??
                                        [])
                                    .map((timeSlot) {
                              final isSelected = _selectedTimeSlot == timeSlot;
                              return GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _selectedTimeSlot = timeSlot;
                                    });
                                  },
                                  child: Container(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 4.w, vertical: 1.5.h),
                                      decoration: BoxDecoration(
                                          color: isSelected
                                              ? (isDark
                                                  ? AppTheme.primaryDark
                                                  : AppTheme.primaryLight)
                                              : (isDark
                                                  ? AppTheme.surfaceDark
                                                  : AppTheme.surfaceLight),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: Border.all(
                                              color: isSelected
                                                  ? (isDark
                                                      ? AppTheme.primaryDark
                                                      : AppTheme.primaryLight)
                                                  : (isDark
                                                      ? AppTheme.dividerDark
                                                      : AppTheme
                                                          .dividerLight))),
                                      child: Text(timeSlot,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(
                                                  color: isSelected
                                                      ? Colors.white
                                                      : Theme.of(context)
                                                          .textTheme
                                                          .bodyMedium
                                                          ?.color,
                                                  fontWeight: isSelected
                                                      ? FontWeight.w600
                                                      : FontWeight.w400))));
                            }).toList()),

                        SizedBox(height: 3.h),

                        // Reason for Visit
                        Text('Reason for Visit (Optional)',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w600)),
                        SizedBox(height: 1.h),
                        TextField(
                            controller: _reasonController,
                            maxLines: 3,
                            decoration: InputDecoration(
                                hintText:
                                    'Describe your symptoms or reason for consultation...',
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12)))),

                        SizedBox(height: 3.h),

                        // Promo Code Section
                        Text('Promo Code',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w600)),
                        SizedBox(height: 1.h),
                        Row(children: [
                          Expanded(
                              child: TextField(
                                  controller: _promoController,
                                  decoration: InputDecoration(
                                      hintText: 'Enter promo code',
                                      border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(12))))),
                          SizedBox(width: 3.w),
                          ElevatedButton(
                              onPressed: _applyPromoCode,
                              child: Text('Apply'),
                              style: ElevatedButton.styleFrom(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 6.w, vertical: 2.h))),
                        ]),

                        if (_isPromoApplied) ...[
                          SizedBox(height: 1.h),
                          Container(
                              padding: EdgeInsets.all(3.w),
                              decoration: BoxDecoration(
                                  color: AppTheme.successLight
                                      .withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                      color: AppTheme.successLight
                                          .withValues(alpha: 0.3))),
                              child: Row(children: [
                                CustomIconWidget(
                                    iconName: 'check_circle',
                                    color: AppTheme.successLight,
                                    size: 4.w),
                                SizedBox(width: 2.w),
                                Text(
                                    'Promo code applied! ৳${_discountAmount.toInt()} discount',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                            color: AppTheme.successLight,
                                            fontWeight: FontWeight.w500)),
                              ])),
                        ],

                        SizedBox(height: 3.h),

                        // Payment Method
                        Text('Payment Method',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w600)),
                        SizedBox(height: 1.h),

                        Column(
                            children: ['Card', 'Mobile Banking', 'Cash']
                                .map((method) {
                          return RadioListTile<String>(
                              value: method,
                              groupValue: _paymentMethod,
                              onChanged: (value) {
                                setState(() {
                                  _paymentMethod = value!;
                                });
                              },
                              title: Text(method),
                              contentPadding: EdgeInsets.zero);
                        }).toList()),

                        SizedBox(height: 3.h),

                        // Fee Summary
                        Container(
                            padding: EdgeInsets.all(4.w),
                            decoration: BoxDecoration(
                                color: isDark
                                    ? AppTheme.surfaceDark
                                    : AppTheme.surfaceLight,
                                borderRadius: BorderRadius.circular(12)),
                            child: Column(children: [
                              Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('Consultation Fee',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium),
                                    Text('৳${originalFee.toInt()}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium),
                                  ]),
                              if (_isPromoApplied) ...[
                                SizedBox(height: 1.h),
                                Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('Discount',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(
                                                  color:
                                                      AppTheme.successLight)),
                                      Text('-৳${_discountAmount.toInt()}',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(
                                                  color:
                                                      AppTheme.successLight)),
                                    ]),
                              ],
                              SizedBox(height: 1.h),
                              const Divider(),
                              SizedBox(height: 1.h),
                              Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('Total Amount',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                                fontWeight: FontWeight.w600)),
                                    Text('৳${finalFee.toInt()}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                                fontWeight: FontWeight.w600,
                                                color: isDark
                                                    ? AppTheme.primaryDark
                                                    : AppTheme.primaryLight)),
                                  ]),
                            ])),

                        SizedBox(height: 4.h),
                      ]))),

          // Book Appointment Button
          Container(
              padding: EdgeInsets.all(4.w),
              child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                      onPressed:
                          _selectedTimeSlot.isNotEmpty ? _confirmBooking : null,
                      child: Text('Confirm Appointment - ৳${finalFee.toInt()}'),
                      style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 2.h))))),
        ]));
  }

  void _applyPromoCode() {
    final promoCode = _promoController.text.trim().toLowerCase();

    // Mock promo code validation
    if (promoCode == 'health20' || promoCode == 'newuser') {
      setState(() {
        _isPromoApplied = true;
        _discountAmount =
            (widget.doctor['fee'] as num).toDouble() * 0.2; // 20% discount
      });

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Promo code applied successfully!'),
          backgroundColor: AppTheme.successLight,
          behavior: SnackBarBehavior.floating));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Invalid promo code'),
          backgroundColor: AppTheme.errorLight,
          behavior: SnackBarBehavior.floating));
    }
  }

  void _confirmBooking() {
    final bookingDetails = {
      'doctor': widget.doctor,
      'date': _selectedDate,
      'timeSlot': _selectedTimeSlot,
      'reason': _reasonController.text,
      'paymentMethod': _paymentMethod,
      'originalFee': (widget.doctor['fee'] as num).toDouble(),
      'discountAmount': _discountAmount,
      'finalAmount': (widget.doctor['fee'] as num).toDouble() - _discountAmount,
      'promoCode': _isPromoApplied ? _promoController.text : null,
    };

    widget.onBookingConfirmed(bookingDetails);
  }
}