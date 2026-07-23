import 'package:flutter/material.dart';

class SceneProjection {
  final Size screenSize;
  final double cameraY = 1.0;
  final double focalLength = 1.0; 
  
  late final double horizonY;
  late final double cx;

  SceneProjection(this.screenSize) {
    cx = screenSize.width / 2;
    horizonY = screenSize.height * 0.38;
  }

  ProjectedPoint project(double worldX, double worldY, double worldZ) {
    if (worldZ <= 0.01) worldZ = 0.01;
    
    double relativeY = worldY - cameraY;
    double scale = focalLength / worldZ;
    
    double screenX = cx + (worldX * scale * screenSize.width / 2);
    double screenY = horizonY - (relativeY * scale * screenSize.height / 2);
    
    return ProjectedPoint(screenX, screenY, scale);
  }
}

class ProjectedPoint {
  final double x, y, scale;
  ProjectedPoint(this.x, this.y, this.scale);
}
