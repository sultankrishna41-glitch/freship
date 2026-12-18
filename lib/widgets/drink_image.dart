import 'package:flutter/material.dart';

/// Network media with an honest placeholder; no unrelated fallback images.
class DrinkImage extends StatelessWidget {
  final String imageUrl;
  final String? semanticLabel;
  final BoxFit fit;
  final double? width;
  final double? height;

  const DrinkImage({
    super.key,
    required this.imageUrl,
    this.semanticLabel,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    Widget placeholder({bool failed = false}) => ColoredBox(
      color: colors.primaryContainer,
      child: Center(
        child: Icon(
          failed ? Icons.broken_image_outlined : Icons.local_drink_outlined,
          color: colors.onPrimaryContainer,
          size: 40,
          semanticLabel: 'Gambar belum tersedia',
        ),
      ),
    );
    final uri = Uri.tryParse(imageUrl.trim());
    final valid =
        uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty;
    return SizedBox(
      width: width,
      height: height,
      child: valid
          ? Image.network(
              imageUrl.trim(),
              fit: fit,
              width: width,
              height: height,
              semanticLabel: semanticLabel,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                final total = progress.expectedTotalBytes;
                return ColoredBox(
                  color: colors.surfaceContainerLow,
                  child: Center(
                    child: SizedBox.square(
                      dimension: 26,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        value: total != null && total > 0
                            ? progress.cumulativeBytesLoaded / total
                            : null,
                      ),
                    ),
                  ),
                );
              },
              errorBuilder: (_, error, stackTrace) => placeholder(failed: true),
            )
          : placeholder(),
    );
  }
}
