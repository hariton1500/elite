import 'package:elite/renderer/wireframe_renderer.dart';
import 'dart:math' as math;

class Enemy {
  final String name;
  final Vector3 position;
  final Vector3 velocity;
  int shields;
  final int maxShields;
  bool isDestroyed;
  
  Enemy({
    required this.name,
    required this.position,
    required this.velocity,
    required this.shields,
    required this.maxShields,
    this.isDestroyed = false,
  });
  
  void update() {
    if (!isDestroyed) {
      position.x += velocity.x;
      position.y += velocity.y;
      position.z += velocity.z;
    }
  }
  
  void takeDamage(int damage) {
    shields -= damage;
    if (shields <= 0) {
      shields = 0;
      isDestroyed = true;
    }
  }
  
  static Enemy generateRandom(Vector3 playerPos) {
    final random = math.Random();
    final angle = random.nextDouble() * 2 * math.pi;
    final distance = 5 + random.nextDouble() * 10;
    
    return Enemy(
      name: _randomEnemyName(),
      position: Vector3(
        playerPos.x + math.cos(angle) * distance,
        playerPos.y + (random.nextDouble() - 0.5) * 2,
        playerPos.z + math.sin(angle) * distance,
      ),
      velocity: Vector3(
        (random.nextDouble() - 0.5) * 0.1,
        (random.nextDouble() - 0.5) * 0.1,
        (random.nextDouble() - 0.5) * 0.1,
      ),
      shields: 50 + random.nextInt(50),
      maxShields: 50 + random.nextInt(50),
    );
  }
  
  static String _randomEnemyName() {
    final names = ['Pirate', 'Thargoid', 'Mamba', 'Sidewinder', 'Cobra'];
    return names[math.Random().nextInt(names.length)];
  }
}
