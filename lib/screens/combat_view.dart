import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:elite/renderer/wireframe_renderer.dart';
import 'package:elite/renderer/cockpit_hud.dart';
import 'package:elite/renderer/starfield.dart';
import 'package:elite/models/game_state.dart';
import 'package:elite/models/enemy.dart';
import 'package:elite/models/laser.dart';

class CombatView extends StatefulWidget {
  final GameState gameState;
  final VoidCallback onMenuPressed;
  final VoidCallback? onHelpPressed;
  
  const CombatView({
    super.key,
    required this.gameState,
    required this.onMenuPressed,
    this.onHelpPressed,
  });
  
  @override
  State<CombatView> createState() => _CombatViewState();
}

class _CombatViewState extends State<CombatView> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late FocusNode _focusNode;
  double _rotationY = 0;
  double _rotationX = 0;
  double _rotationZ = 0;
  
  // Скорости вращения (инерция)
  double _velocityX = 0;
  double _velocityY = 0;
  double _velocityZ = 0;
  
  // Скорость движения
  double _speed = 0;
  
  Vector3 _playerPos = Vector3(0, 0, 0);
  List<Enemy> _enemies = [];
  List<Laser> _lasers = [];
  bool _inCombat = false;
  late Starfield _starfield;
  DateTime _lastFrameTime = DateTime.now();
  
  static const double _damping = 1.0; // Затухание скорости (отключено)
  static const double _maxVelocity = 0.1; // Максимальная скорость вращения
  static const double _acceleration = 0.002; // Ускорение вращения при нажатии
  static const double _speedDamping = 1.0; // Затухание скорости движения (отключено)
  static const double _maxSpeed = 0.5; // Максимальная скорость движения
  static const double _speedAcceleration = 0.01; // Ускорение движения при нажатии
  
  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 16),
    )..repeat();
    
    _controller.addListener(_updateCombat);
    
    // Генерируем звездное небо
    _starfield = Starfield.generate(count: 500);
    
    _startCombat();
  }
  
  void _startCombat() {
    setState(() {
      _inCombat = true;
      _enemies = List.generate(
        math.Random().nextInt(3) + 1,
        (_) => Enemy.generateRandom(_playerPos),
      );
    });
  }
  
  void _updateCombat() {
    // Вычисляем deltaTime
    final now = DateTime.now();
    final deltaTime = (now.difference(_lastFrameTime).inMilliseconds) / 1000.0;
    _lastFrameTime = now;
    
    // Применяем инерцию вращения
    _velocityX *= _damping;
    _velocityY *= _damping;
    _velocityZ *= _damping;
    
    // Применяем затухание скорости движения
    _speed *= _speedDamping;
    
    setState(() {
      // Применяем скорости к углам
      _rotationX += _velocityX;
      _rotationY += _velocityY;
      _rotationZ += _velocityZ;
      
      // Ограничиваем углы
      _rotationX = _rotationX.clamp(-1.5, 1.5);
      _rotationZ = _rotationZ.clamp(-3.14, 3.14);
      
      // Движение вперед с учетом ориентации
      if (_speed.abs() > 0.001) {
        // Направление вперед в локальной системе координат (по оси Z)
        var direction = Vector3(0, 0, -1);
        
        // Применяем вращения к направлению
        direction = direction.rotateY(_rotationY);
        direction = direction.rotateX(_rotationX);
        direction = direction.rotateZ(_rotationZ);
        
        // Нормализуем и применяем скорость
        direction = direction.normalize();
        _playerPos = _playerPos + direction * _speed;
      }
      
      // Обновляем лазеры
      for (var laser in _lasers) {
        laser.update(deltaTime);
      }
      _lasers.removeWhere((l) => !l.isActive);
      
      // Восстанавливаем энергию
      widget.gameState.regenerateEnergy(deltaTime);
      
      // Останавливаем очень медленные вращения
      if (_velocityX.abs() < 0.0001) _velocityX = 0;
      if (_velocityY.abs() < 0.0001) _velocityY = 0;
      if (_velocityZ.abs() < 0.0001) _velocityZ = 0;
      
      // Останавливаем очень медленное движение
      if (_speed.abs() < 0.001) _speed = 0;
    });
    
    if (!_inCombat) return;
    
    setState(() {
      for (var enemy in _enemies) {
        enemy.update();
      }
      _enemies.removeWhere((e) => e.isDestroyed);
      
      if (_enemies.isEmpty) {
        _inCombat = false;
        widget.gameState.killCount++;
        widget.gameState.credits += 100;
      }
    });
  }
  
  void _fireLaser() {
    if (!_inCombat || _enemies.isEmpty) return;
    
    // Проверяем энергию
    if (widget.gameState.energy < 5) return;
    
    setState(() {
      // Тратим энергию на выстрел
      widget.gameState.energy = (widget.gameState.energy - 5).clamp(0, widget.gameState.ship.maxEnergy);
      
      // Создаем два визуальных луча - с левого и правого бортов
      // Направление вперед в локальной системе координат
      var forwardDirection = Vector3(0, 0, -1);
      forwardDirection = forwardDirection.rotateY(_rotationY);
      forwardDirection = forwardDirection.rotateX(_rotationX);
      forwardDirection = forwardDirection.rotateZ(_rotationZ);
      forwardDirection = forwardDirection.normalize();
      
      // Позиции бортов в локальной системе координат (больше смещение и немного вперед)
      final leftBortOffset = Vector3(-1.5, 0, -1); // Левый борт, немного вперед
      final rightBortOffset = Vector3(1.5, 0, -1); // Правый борт, немного вперед
      
      // Применяем вращения к смещениям бортов
      var leftOffset = leftBortOffset;
      leftOffset = leftOffset.rotateY(_rotationY);
      leftOffset = leftOffset.rotateX(_rotationX);
      leftOffset = leftOffset.rotateZ(_rotationZ);
      
      var rightOffset = rightBortOffset;
      rightOffset = rightOffset.rotateY(_rotationY);
      rightOffset = rightOffset.rotateX(_rotationX);
      rightOffset = rightOffset.rotateZ(_rotationZ);
      
      // Позиции начала лучей
      final leftStart = _playerPos + leftOffset;
      final rightStart = _playerPos + rightOffset;
      
      // Создаем два луча
      _lasers.add(Laser(
        start: leftStart,
        direction: forwardDirection,
        maxLifetime: 0.2, // Луч виден 0.2 секунды
      ));
      
      _lasers.add(Laser(
        start: rightStart,
        direction: forwardDirection,
        maxLifetime: 0.2, // Луч виден 0.2 секунды
      ));
      
      final nearestEnemy = _enemies.reduce((a, b) {
        final distA = (a.position - _playerPos).length;
        final distB = (b.position - _playerPos).length;
        return distA < distB ? a : b;
      });
      
      final distance = (nearestEnemy.position - _playerPos).length;
      if (distance < 10) {
        nearestEnemy.takeDamage(10);
        if (nearestEnemy.isDestroyed) {
          widget.gameState.killCount++;
          widget.gameState.credits += 50;
        }
      }
    });
  }
  
  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }
  
  void _handleKeyEvent(KeyEvent event) {
    if (event is KeyDownEvent || event is KeyRepeatEvent) {
      // Увеличиваем скорость вращения
      if (event.logicalKey == LogicalKeyboardKey.keyA) {
        _velocityX = (_velocityX - _acceleration).clamp(-_maxVelocity, _maxVelocity);
      } else if (event.logicalKey == LogicalKeyboardKey.keyZ) {
        _velocityX = (_velocityX + _acceleration).clamp(-_maxVelocity, _maxVelocity);
      } else if (event.logicalKey == LogicalKeyboardKey.keyN) {
        _velocityZ = (_velocityZ - _acceleration).clamp(-_maxVelocity, _maxVelocity);
      } else if (event.logicalKey == LogicalKeyboardKey.keyM) {
        _velocityZ = (_velocityZ + _acceleration).clamp(-_maxVelocity, _maxVelocity);
      } else if (event.logicalKey == LogicalKeyboardKey.keyW) {
        // Увеличение скорости движения
        _speed = (_speed + _speedAcceleration).clamp(0, _maxSpeed);
      } else if (event.logicalKey == LogicalKeyboardKey.keyQ) {
        // Уменьшение скорости движения (торможение)
        _speed = (_speed - _speedAcceleration).clamp(-_maxSpeed, _maxSpeed);
      } else if (event.logicalKey == LogicalKeyboardKey.space) {
        // Выстрел
        _fireLaser();
      }
    } else if (event is KeyUpEvent) {
      // При отпускании клавиши скорость продолжает применяться, но затухает
      // Это уже обрабатывается в _updateCombat через damping
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: _handleKeyEvent,
      child: GestureDetector(
        onPanUpdate: (details) {
          // Добавляем скорость от жестов
          _velocityY += details.delta.dx * 0.0001;
          _velocityX = (_velocityX + details.delta.dy * 0.0001).clamp(-_maxVelocity, _maxVelocity);
        },
        onTap: _fireLaser,
        child: Container(
          color: Colors.black,
          child: Stack(
          children: [
            // Звездное небо (фон)
            CustomPaint(
              painter: StarfieldPainter(
                starfield: _starfield,
                cameraPos: _playerPos,
                cameraRot: Vector3(_rotationX, _rotationY, _rotationZ),
                fov: 1.0,
              ),
              size: Size.infinite,
            ),
            // Враги и объекты
            CustomPaint(
              painter: CombatPainter(
                playerPos: _playerPos,
                enemies: _enemies,
                lasers: _lasers,
                cameraRot: Vector3(_rotationX, _rotationY, _rotationZ),
                fov: 1.0,
              ),
              size: Size.infinite,
            ),
            CustomPaint(
              painter: CockpitHUD(gameState: widget.gameState, mode: 'COMBAT'),
              size: Size.infinite,
            ),
            // Прицел в центре
            Center(
              child: CustomPaint(
                painter: ReticlePainter(),
                size: const Size(100, 100),
              ),
            ),
            // Индикатор боя
            if (_inCombat && _enemies.isNotEmpty)
              Positioned(
                top: 50,
                right: 20,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.7),
                    border: Border.all(color: Colors.red, width: 2),
                  ),
                  child: Text(
                    'COMBAT\nEnemies: ${_enemies.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontFamily: 'monospace',
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            else if (!_inCombat)
              Positioned(
                top: 50,
                right: 20,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.7),
                    border: Border.all(color: Colors.green, width: 2),
                  ),
                  child: const Text(
                    'ALL CLEAR',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
              ),
            // Подсказка
            Positioned(
              bottom: 90,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.7),
                    border: Border.all(color: Colors.yellow, width: 1),
                  ),
                  child: const Text(
                    'TAP TO FIRE',
                    style: TextStyle(
                      color: Colors.yellow,
                      fontSize: 12,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
              ),
            ),
            // Кнопка помощи
            if (widget.onHelpPressed != null)
              Positioned(
                top: 10,
                right: 10,
                child: IconButton(
                  icon: const Icon(Icons.help_outline, color: Colors.white),
                  onPressed: widget.onHelpPressed,
                  tooltip: 'Help',
                ),
              ),
          ],
        ),
      ),
      ),
    );
  }
}

class CombatPainter extends CustomPainter {
  final Vector3 playerPos;
  final List<Enemy> enemies;
  final List<Laser> lasers;
  final Vector3 cameraRot;
  final double fov;
  
  CombatPainter({
    required this.playerPos,
    required this.enemies,
    required this.lasers,
    required this.cameraRot,
    required this.fov,
  });
  
  @override
  void paint(Canvas canvas, Size size) {
    final enemyPaint = Paint()
      ..color = Colors.red
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    
    // Draw lasers
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    
    // Отслеживаем, какой луч левый, какой правый
    int laserIndex = 0;
    
    for (var laser in lasers) {
      if (!laser.isActive) continue;
      
      // Направление взгляда (уже повернутое в laser.direction)
      var dir = laser.direction;
      dir = dir.rotateY(cameraRot.y);
      dir = dir.rotateX(cameraRot.x);
      dir = dir.rotateZ(cameraRot.z);
      
      // Определяем смещение для левого/правого борта
      // Первый луч - левый, второй - правый
      final sideOffset = laserIndex % 2 == 0 ? -40.0 : 40.0;
      laserIndex++;
      
      // Начало луча - центр экрана с небольшим смещением влево/вправо
      final startX = centerX + sideOffset;
      final startY = centerY;
      
      // Конец луча - в направлении взгляда, уходит в бесконечность
      // Используем перспективную проекцию направления
      final laserLength = size.width * 3; // Очень длинный луч
      
      // Проецируем направление на экран
      // Если dir.z отрицательный (вперед), проецируем через перспективу
      final scale = size.width / 2;
      final fovScale = 1.0;
      
      // Проецируем направление как будто оно на расстоянии 5 единиц
      final projZ = 5.0;
      final projX = dir.x / projZ * scale * fovScale;
      final projY = -dir.y / projZ * scale * fovScale; // Отрицаем Y
      
      // Конец луча - в направлении взгляда
      final endX = startX + projX * laserLength;
      final endY = startY + projY * laserLength;
      
      // Яркость луча зависит от оставшегося времени жизни
      final alpha = laser.lifetime / laser.maxLifetime;
      
      final laserPaint = Paint()
        ..color = Colors.red.withOpacity(alpha * 0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;
      
      // Внешний слой (яркий)
      final outerPaint = Paint()
        ..color = Colors.yellow.withOpacity(alpha * 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5;
      
      // Рисуем луч от начала до конца
      canvas.drawLine(
        Offset(startX, startY),
        Offset(endX, endY),
        outerPaint,
      );
      canvas.drawLine(
        Offset(startX, startY),
        Offset(endX, endY),
        laserPaint,
      );
    }
    
    // Draw enemies
    for (var enemy in enemies) {
      if (enemy.isDestroyed) continue;
      
      final enemyRenderer = WireframeRenderer.cube();
      final projected = enemyRenderer.project(
        playerPos,
        cameraRot,
        fov,
        size,
      );
      
      for (var edge in enemyRenderer.edges) {
        final p1 = projected[edge[0]];
        final p2 = projected[edge[1]];
        
        if (p1.dx > -500 && p1.dx < size.width + 500 &&
            p2.dx > -500 && p2.dx < size.width + 500) {
          canvas.drawLine(p1, p2, enemyPaint);
        }
      }
    }
  }
  
  @override
  bool shouldRepaint(CombatPainter oldDelegate) => true;
}
