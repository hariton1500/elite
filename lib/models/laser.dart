import 'package:elite/renderer/wireframe_renderer.dart';

class Laser {
  final Vector3 start;
  final Vector3 direction;
  double lifetime;
  final double maxLifetime;
  
  Laser({
    required this.start,
    required this.direction,
    required this.maxLifetime,
  }) : lifetime = maxLifetime;
  
  void update(double deltaTime) {
    lifetime -= deltaTime;
  }
  
  bool get isActive => lifetime > 0;
  
  Vector3 get end {
    // Луч уходит в бесконечность - используем очень большое расстояние
    const double infiniteLength = 10000.0;
    return start + direction * infiniteLength;
  }
}
