import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../network/dio_client.dart';

final partnerPresignedUrlProvider =
    FutureProvider.family<String, String>((ref, originalUrl) async {
  if (!originalUrl.contains('fixhub-uploads.s3')) {
    return originalUrl;
  }

  final dio = ref.read(dioProvider);
  try {
    final response = await dio.get(
      '/users/presigned-get-url',
      queryParameters: {'url': originalUrl},
    );
    final data = response.data;
    if (data is Map && data['data'] is Map && data['data']['downloadUrl'] != null) {
      return data['data']['downloadUrl'] as String;
    }
    return originalUrl;
  } catch (_) {
    return originalUrl;
  }
});

/// Resolves private S3 URLs into short-lived presigned GET URLs before rendering.
class FpNetworkImage extends ConsumerWidget {
  const FpNetworkImage(
    this.url, {
    super.key,
    this.fit = BoxFit.cover,
    this.errorBuilder,
  });

  final String? url;
  final BoxFit fit;
  final ImageErrorWidgetBuilder? errorBuilder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (url == null || url!.isEmpty) {
      return errorBuilder != null
          ? errorBuilder!(context, Object(), null)
          : const SizedBox.shrink();
    }

    final presignedAsync = ref.watch(partnerPresignedUrlProvider(url!));
    return presignedAsync.when(
      data: (resolvedUrl) => Image.network(
        resolvedUrl,
        fit: fit,
        errorBuilder: errorBuilder,
      ),
      loading: () => const Center(
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      error: (err, st) => errorBuilder != null
          ? errorBuilder!(context, err, st)
          : const SizedBox.shrink(),
    );
  }
}
