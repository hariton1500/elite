import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:elite/renderer/wireframe_renderer.dart';

class Star {
  final Vector3 direction; // Направление к звезде (единичный вектор)
  final double brightness;
  
  Star({
    required this.direction,
    required this.brightness,
  });
  
  static Star generateRandom() {
    final random = math.Random();
    
    // Генерируем случайное направление на сфере (единичный вектор)
    final theta = random.nextDouble() * 2 * math.pi;
    final phi = math.acos(2 * random.nextDouble() - 1);
    
    final x = math.sin(phi) * math.cos(theta);
    final y = math.sin(phi) * math.sin(theta);
    final z = math.cos(phi);
    
    return Star(
      direction: Vector3(x, y, z).normalize(),
      brightness: 0.5 + random.nextDouble() * 0.5, // Яркость от 0.5 до 1.0
    );
  }
}

class Starfield {
  final List<Star> stars;
  
  Starfield({required this.stars});
  
  factory Starfield.generate({int count = 500}) {
    final stars = <Star>[];
    for (int i = 0; i < count; i++) {
      stars.add(Star.generateRandom());
    }
    return Starfield(stars: stars);
  }
  
  List<Offset> project(Vector3 cameraPos, Vector3 cameraRot, double fov, Size screenSize) {
    final projected = <Offset>[];
    final centerX = screenSize.width / 2;
    final centerY = screenSize.height / 2;
    final scale = screenSize.width / 2;
    
    // Фиксированное расстояние для бесконечных звезд (очень большое значение)
    const double infiniteDistance = 10000.0;
    
    for (var star in stars) {
      // Для бесконечных звезд используем только направление, не позицию камеры
      var v = star.direction * infiniteDistance;
      
      // Применяем только вращения камеры (позиция камеры не влияет)
      v = v.rotateY(cameraRot.y);
      v = v.rotateX(cameraRot.x);
      v = v.rotateZ(cameraRot.z);
      
      // Перспективная проекция (z всегда будет большое значение)
      if (v.z > 0.1) {
        final z = v.z * fov;
        final x = centerX + (v.x / z) * scale;
        final y = centerY - (v.y / z) * scale;
        
        // Проверяем, что звезда в пределах экрана
        if (x >= -100 && x <= screenSize.width + 100 &&
            y >= -100 && y <= screenSize.height + 100) {
          projected.add(Offset(x, y));
        } else {
          projected.add(Offset(-2000, -2000)); // Вне экрана
        }
      } else {
        projected.add(Offset(-2000, -2000)); // Позади камеры
      }
    }
    
    return projected;
  }
}

class StarfieldPainter extends CustomPainter {
  final Starfield starfield;
  final Vector3 cameraPos;
  final Vector3 cameraRot;
  final double fov;
  
  StarfieldPainter({
    required this.starfield,
    required this.cameraPos,
    required this.cameraRot,
    required this.fov,
  });
  
  @override
  void paint(Canvas canvas, Size size) {
    final projected = starfield.project(cameraPos, cameraRot, fov, size);
    
    for (int i = 0; i < starfield.stars.length; i++) {
      final star = starfield.stars[i];
      final pos = projected[i];
      
      // Пропускаем звезды вне экрана
      if (pos.dx < -1000) continue;
      
      // Размер и яркость звезды зависят от яркости
      final starPaint = Paint()
        ..color = Colors.white.withOpacity(star.brightness)
        ..style = PaintingStyle.fill;
      
      // Размер звезды зависит от яркости (от 1 до 2 пикселей)
      final starSize = star.brightness * 2;
      canvas.drawCircle(pos, starSize, starPaint);
    }
  }
  
  @override
  bool shouldRepaint(StarfieldPainter oldDelegate) => 
      oldDelegate.cameraRot.x != cameraRot.x ||
      oldDelegate.cameraRot.y != cameraRot.y ||
      oldDelegate.cameraRot.z != cameraRot.z;
      // Позиция камеры больше не влияет на звезды (они бесконечно далеко)
}
