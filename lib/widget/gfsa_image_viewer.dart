import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:logix_app/controller/gfsa_api_client.dart';
import 'package:logix_app/Constants.dart';

class GfsaImageViewer {
  const GfsaImageViewer._();

  static void show(String imageUrl) {
    if (imageUrl.isEmpty) return;

    final fullUrl = imageUrl.startsWith('http')
        ? imageUrl
        : '${GfsaApiClient.baseUrl}${imageUrl.startsWith('/') ? '' : '/'}$imageUrl';

    Get.to(
      () => _FullscreenImageViewer(imageUrl: fullUrl),
      opaque: false,
      fullscreenDialog: true,
      transition: Transition.fadeIn,
    );
  }
}

class _FullscreenImageViewer extends StatefulWidget {
  const _FullscreenImageViewer({required this.imageUrl});
  final String imageUrl;

  @override
  State<_FullscreenImageViewer> createState() => _FullscreenImageViewerState();
}

class _FullscreenImageViewerState extends State<_FullscreenImageViewer> {
  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: () => Get.back(),
              child: InteractiveViewer(
                minScale: 0.5,
                maxScale: 4.0,
                child: Image.network(
                  widget.imageUrl,
                  fit: BoxFit.contain,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    );
                  },
                  errorBuilder: (_, __, ___) => const Center(
                    child: Icon(Icons.broken_image_rounded,
                        color: Colors.white, size: 48),
                  ),
                ),
              ),
            ),
          ),
          PositionedDirectional(
            top: 20,
            end: 20,
            child: Material(
              color: Colors.black26,
              shape: const CircleBorder(),
              child: IconButton(
                onPressed: () => Get.back(),
                icon: const Icon(Icons.close_rounded, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class GfsaZoomIcon extends StatelessWidget {
  const GfsaZoomIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return PositionedDirectional(
      bottom: 10.r,
      end: 10.r,
      child: Container(
        padding: EdgeInsets.all(6.r),
        decoration: BoxDecoration(
          color: kColorsDeepPrimary.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        ),
        child: Icon(
          Icons.zoom_in_rounded,
          color: Colors.white,
          size: 18.r,
        ),
      ),
    );
  }
}

