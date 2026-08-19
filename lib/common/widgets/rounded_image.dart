import 'dart:io';
import 'dart:typed_data';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:learning_management_system/common/widgets/shimmer.dart';
import '../../../utils/constants/sizes.dart';
import '../../utils/constants/enums.dart';

class TRoundedImage extends StatelessWidget {
  const TRoundedImage({
    super.key,
    this.image,
    this.file,
    this.border,
    this.width = 56,
    this.height = 56,
    this.memoryImage,
    this.overlayColor,
    required this.imageType,
    this.backgroundColor,
    this.padding = TSizes.sm,
    this.margin,
    this.fit = BoxFit.contain,
    this.applyImageRadius = true,
    this.borderRadius = TSizes.md,
    this.isCircular = false,
  });

  final bool applyImageRadius;
  final bool isCircular;
  final BoxBorder? border;
  final double borderRadius;
  final BoxFit? fit;
  final String? image;
  final File? file;
  final ImageType imageType;
  final Color? overlayColor;
  final Color? backgroundColor;
  final Uint8List? memoryImage;
  final double width, height, padding;
  final double? margin;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      margin: margin != null ? EdgeInsets.all(margin!) : null,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        border: border,
        color: backgroundColor,
        borderRadius: isCircular
            ? BorderRadius.circular(width)
            : BorderRadius.circular(borderRadius),
      ),
      child: _buildImageWidget(),
    );
  }

  Widget _buildImageWidget() {
    try {
      switch (imageType) {
        case ImageType.network:
          return _buildNetworkImage();
        case ImageType.memory:
          return _buildMemoryImage();
        case ImageType.file:
          return _buildFileImage();
        case ImageType.asset:
          return _buildAssetImage();
      }
    } catch (e) {
      debugPrint('Image loading error: $e');
      return _buildErrorWidget();
    }
  }

  Widget _buildNetworkImage() {
    if (image == null || image!.isEmpty) return _buildErrorWidget();

    return CachedNetworkImage(
      imageUrl: image!,
      fit: fit,
      color: overlayColor,
      placeholder: (context, url) => _buildShimmer(),
      errorWidget: (context, url, error) {
        debugPrint('Network image failed to load: $error');
        return _buildErrorWidget();
      },
      memCacheHeight: height.toInt(),
      memCacheWidth: width.toInt(),
      httpHeaders: {'Cache-Control': 'no-cache'},
    );
  }

  Widget _buildMemoryImage() {
    if (memoryImage == null || memoryImage!.isEmpty) return _buildErrorWidget();

    return Image.memory(
      memoryImage!,
      fit: fit,
      color: overlayColor,
      errorBuilder: (context, error, stackTrace) {
        debugPrint('Memory image error: $error');
        return _buildErrorWidget();
      },
    );
  }

  Widget _buildFileImage() {
    if (file == null || !file!.existsSync()) return _buildErrorWidget();

    return Image.file(
      file!,
      fit: fit,
      color: overlayColor,
      errorBuilder: (context, error, stackTrace) {
        debugPrint('File image error: $error');
        return _buildErrorWidget();
      },
    );
  }

  Widget _buildAssetImage() {
    if (image == null || image!.isEmpty) return _buildErrorWidget();

    try {
      return Image.asset(
        image!,
        fit: fit,
        color: overlayColor,
        errorBuilder: (context, error, stackTrace) {
          debugPrint('Asset image error: $error');
          return _buildErrorWidget();
        },
      );
    } catch (e) {
      debugPrint('Asset image loading exception: $e');
      return _buildErrorWidget();
    }
  }

  Widget _buildShimmer() {
    return TShimmerEffect(
      width: width - (padding * 2),
      height: height - (padding * 2),
    );
  }

  Widget _buildErrorWidget() {
    return Icon(
      Icons.broken_image,
      size: (width / 2).clamp(24, 48),
      color: Colors.grey[400],
    );
  }
}
