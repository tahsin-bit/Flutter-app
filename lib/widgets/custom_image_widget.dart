import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class CustomImageWidget extends StatelessWidget {
  // নেটওয়ার্ক ইমেজের URL
  final String? networkImageUrl;
  // লোকাল অ্যাসেট ইমেজের পাথ
  final String? assetPath;
  final double width;
  final double height;
  final BoxFit fit;

  /// Optional widget to show when the image fails to load.
  /// If null, a default asset image is shown.
  final Widget? errorWidget;

  const CustomImageWidget({
    Key? key,
    this.networkImageUrl,
    this.assetPath, // নতুন: লোকাল অ্যাসেট পাথ
    this.width = 60,
    this.height = 60,
    this.fit = BoxFit.cover,
    this.errorWidget, required String imageUrl,
  }) : super(key: key);

  get image => null;

  @override
  Widget build(BuildContext context) {
    // যদি assetPath দেওয়া থাকে, তাহলে AssetImage ব্যবহার করুন
    if (assetPath != null && assetPath!.isNotEmpty) {
      return Image.asset(
        assetPath!,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) =>
        errorWidget ??
            Image.asset(
              "assets/images/no-image.jpg", // ফলব্যাক ইমেজ
              fit: fit,
              width: width,
              height: height,
            ),
      );
    }
    // যদি networkImageUrl দেওয়া থাকে, তাহলে CachedNetworkImage ব্যবহার করুন
    else if (networkImageUrl != null && networkImageUrl!.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: networkImageUrl!,
        width: width,
        height: height,
        fit: fit,
        errorWidget: (context, url, error) =>
        errorWidget ??
            Image.asset(
              "assets/images/no-image.jpg", // ফলব্যাক ইমেজ
              fit: fit,
              width: width,
              height: height,
            ),
        placeholder: (context, url) => Container(
          width: width,
          height: height,
          color: Colors.grey[200],
          child: const Center(child: CircularProgressIndicator()),
        ),
      );
    } else {
      // যদি networkImageUrl বা assetPath কোনোটাই না থাকে, তাহলে ডিফল্ট এরর উইজেট দেখান
      return errorWidget ??
          Image.asset(
            "assets/images/no-image.jpg", // ফলব্যাক ইমেজ
            fit: fit,
            width: width,
            height: height,
          );
    }
  }
}
