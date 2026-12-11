import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'network_service.dart';

class GlobalConnectionBanner extends StatelessWidget {
  final Widget child;

  const GlobalConnectionBanner({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final networkService = Get.find<NetworkService>();

    return Column(
      children: [
        Expanded(child: child),
        Obx(() {
          if (!networkService.isOnline.value) {
            return Container(
              width: double.infinity,
              color: Colors.red[700],
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.wifi_off, color: Colors.white, size: 16),
                  SizedBox(width: 8),
                  Text(
                    'غير متصل بالإنترنت - يتم العمل محلياً (Offline-First Mode)',
                    style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            );
          }
          return const SizedBox.shrink();
        }),
      ],
    );
  }
}
