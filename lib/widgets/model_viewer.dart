import 'package:flutter/material.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';

class Vehicle3DViewer extends StatelessWidget {
  final String modelUrl;

  const Vehicle3DViewer({
    super.key,
    required this.modelUrl,
  });

  @override
  Widget build(BuildContext context) {
    print('MODEL URL: $modelUrl');
    return ModelViewer(
      src: modelUrl,
      alt: '3D vehicle model',
      cameraControls: true,
      autoRotate: true,
      disableZoom: false,
      backgroundColor: Colors.transparent,
    );
  }
}