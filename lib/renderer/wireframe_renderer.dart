import 'dart:math' as math;
import 'package:flutter/material.dart';

class Vector3 {
  double x, y, z;
  
  Vector3(this.x, this.y, this.z);
  
  Vector3 operator +(Vector3 other) => Vector3(x + other.x, y + other.y, z + other.z);
  Vector3 operator -(Vector3 other) => Vector3(x - other.x, y - other.y, z - other.z);
  Vector3 operator *(double scalar) => Vector3(x * scalar, y * scalar, z * scalar);
  
  double get length => math.sqrt(x * x + y * y + z * z);
  Vector3 normalize() {
    final len = length;
    if (len == 0) return Vector3(0, 0, 0);
    return Vector3(x / len, y / len, z / len);
  }
  
  Vector3 rotateY(double angle) {
    final cos = math.cos(angle);
    final sin = math.sin(angle);
    return Vector3(
      x * cos - z * sin,
      y,
      x * sin + z * cos,
    );
  }
  
  Vector3 rotateX(double angle) {
    final cos = math.cos(angle);
    final sin = math.sin(angle);
    return Vector3(
      x,
      y * cos - z * sin,
      y * sin + z * cos,
    );
  }
  
  Vector3 rotateZ(double angle) {
    final cos = math.cos(angle);
    final sin = math.sin(angle);
    return Vector3(
      x * cos - y * sin,
      x * sin + y * cos,
      z,
    );
  }
}

class WireframeRenderer {
  final List<Vector3> vertices;
  final List<List<int>> edges;
  
  WireframeRenderer({
    required this.vertices,
    required this.edges,
  });
  
  // Create a cube wireframe
  factory WireframeRenderer.cube() {
    final vertices = [
      Vector3(-1, -1, -1), Vector3(1, -1, -1), Vector3(1, 1, -1), Vector3(-1, 1, -1),
      Vector3(-1, -1, 1), Vector3(1, -1, 1), Vector3(1, 1, 1), Vector3(-1, 1, 1),
    ];
    final edges = [
      [0, 1], [1, 2], [2, 3], [3, 0], // front face
      [4, 5], [5, 6], [6, 7], [7, 4], // back face
      [0, 4], [1, 5], [2, 6], [3, 7], // connecting edges
    ];
    return WireframeRenderer(vertices: vertices, edges: edges);
  }
  
  // Create a ship wireframe (simplified)
  factory WireframeRenderer.ship() {
    final vertices = [
      Vector3(0, 0, 2),      // nose
      Vector3(-1, -0.5, -1), // left bottom rear
      Vector3(1, -0.5, -1),  // right bottom rear
      Vector3(0, 1, -1),     // top rear
      Vector3(-0.5, 0, 0),   // left wing
      Vector3(0.5, 0, 0),    // right wing
    ];
    final edges = [
      [0, 1], [0, 2], [0, 3], [0, 4], [0, 5],
      [1, 2], [1, 3], [1, 4],
      [2, 3], [2, 5],
      [3, 4], [3, 5],
      [4, 5],
    ];
    return WireframeRenderer(vertices: vertices, edges: edges);
  }
  
  List<Offset> project(Vector3 cameraPos, Vector3 cameraRot, double fov, Size screenSize) {
    final projected = <Offset>[];
    final centerX = screenSize.width / 2;
    final centerY = screenSize.height / 2;
    final scale = screenSize.width / 2;
    
    for (var vertex in vertices) {
      // Rotate around camera
      var v = vertex - cameraPos;
      v = v.rotateY(cameraRot.y);
      v = v.rotateX(cameraRot.x);
      v = v.rotateZ(cameraRot.z);
      
      // Perspective projection
      if (v.z > 0.1) {
        final z = v.z * fov;
        final x = centerX + (v.x / z) * scale;
        final y = centerY - (v.y / z) * scale;
        projected.add(Offset(x, y));
      } else {
        projected.add(Offset(-1000, -1000)); // Behind camera
      }
    }
    
    return projected;
  }
}
