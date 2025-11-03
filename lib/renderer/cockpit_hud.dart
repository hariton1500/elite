import 'package:flutter/material.dart';
import 'package:elite/models/game_state.dart';

class CockpitHUD extends CustomPainter {
  final GameState gameState;
  final String mode;
  
  CockpitHUD({required this.gameState, this.mode = 'SPACE'});
  
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    
    final textStyle = TextStyle(
      color: Colors.white,
      fontSize: 12,
      fontFamily: 'monospace',
    );
    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );
    
    // Верхняя рамка кабины
    canvas.drawLine(
      Offset(0, 40),
      Offset(size.width, 40),
      paint,
    );
    
    // Нижняя рамка кабины
    canvas.drawLine(
      Offset(0, size.height - 80),
      Offset(size.width, size.height - 80),
      paint,
    );
    
    // Левая панель - щиты
    final shieldPercent = gameState.shields / gameState.ship.maxShields;
    final shieldBarWidth = 100.0;
    final shieldBarHeight = 20.0;
    final shieldX = 20.0;
    final shieldY = size.height - 60.0;
    
    // Рамка индикатора щитов
    canvas.drawRect(
      Rect.fromLTWH(shieldX, shieldY, shieldBarWidth, shieldBarHeight),
      paint,
    );
    
    // Заполнение щитов
    final shieldFillPaint = Paint()
      ..color = shieldPercent > 0.3 ? Colors.green : Colors.red
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTWH(shieldX + 2, shieldY + 2, 
          (shieldBarWidth - 4) * shieldPercent, shieldBarHeight - 4),
      shieldFillPaint,
    );
    
    textPainter.text = TextSpan(text: 'SHIELDS', style: textStyle);
    textPainter.layout();
    textPainter.paint(canvas, Offset(shieldX, shieldY - 16));
    
    // Левая панель - энергия
    final energyPercent = gameState.energy / gameState.ship.maxEnergy;
    final energyBarWidth = 100.0;
    final energyBarHeight = 20.0;
    final energyX = 20.0;
    final energyY = size.height - 30.0;
    
    canvas.drawRect(
      Rect.fromLTWH(energyX, energyY, energyBarWidth, energyBarHeight),
      paint,
    );
    
    final energyFillPaint = Paint()
      ..color = energyPercent > 0.3 ? Colors.cyan : Colors.orange
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTWH(energyX + 2, energyY + 2,
          (energyBarWidth - 4) * energyPercent, energyBarHeight - 4),
      energyFillPaint,
    );
    
    textPainter.text = TextSpan(text: 'ENERGY', style: textStyle);
    textPainter.layout();
    textPainter.paint(canvas, Offset(energyX, energyY - 16));
    
    // Правая панель - информация
    final rightX = size.width - 150.0;
    
    // Топливо
    textPainter.text = TextSpan(
      text: 'FUEL: ${gameState.fuel}/${gameState.ship.maxFuel}',
      style: textStyle,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(rightX, size.height - 60));
    
    // Система
    textPainter.text = TextSpan(
      text: 'SYSTEM: ${gameState.currentSystem.name}',
      style: textStyle,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(rightX, size.height - 40));
    
    // Кредиты
    textPainter.text = TextSpan(
      text: 'CREDITS: ${gameState.credits}',
      style: textStyle,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(rightX, size.height - 20));
    
    // Радар (левый верхний угол)
    final radarSize = 80.0;
    final radarX = 20.0;
    final radarY = 50.0;
    
    canvas.drawRect(
      Rect.fromLTWH(radarX, radarY, radarSize, radarSize),
      paint,
    );
    
    // Центр радара
    canvas.drawCircle(
      Offset(radarX + radarSize / 2, radarY + radarSize / 2),
      2,
      paint..style = PaintingStyle.fill,
    );
    
    // Крест радара
    canvas.drawLine(
      Offset(radarX + radarSize / 2, radarY),
      Offset(radarX + radarSize / 2, radarY + radarSize),
      paint..strokeWidth = 1,
    );
    canvas.drawLine(
      Offset(radarX, radarY + radarSize / 2),
      Offset(radarX + radarSize, radarY + radarSize / 2),
      paint..strokeWidth = 1,
    );
    
    textPainter.text = TextSpan(text: 'RADAR', style: textStyle);
    textPainter.layout();
    textPainter.paint(canvas, Offset(radarX, radarY - 16));
    
    // Верхняя панель - статус
    textPainter.text = TextSpan(
      text: mode,
      style: textStyle.copyWith(fontSize: 14),
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(size.width / 2 - textPainter.width / 2, 10));
    
    // Легальный статус
    final statusText = gameState.legalStatus == 0 ? 'CLEAN' : 'WANTED';
    final statusColor = gameState.legalStatus == 0 ? Colors.green : Colors.red;
    textPainter.text = TextSpan(
      text: statusText,
      style: textStyle.copyWith(color: statusColor, fontSize: 12),
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(size.width - textPainter.width - 20, 10));
  }
  
  @override
  bool shouldRepaint(CockpitHUD oldDelegate) => 
      oldDelegate.gameState.shields != gameState.shields ||
      oldDelegate.gameState.energy != gameState.energy ||
      oldDelegate.gameState.fuel != gameState.fuel ||
      oldDelegate.gameState.credits != gameState.credits ||
      oldDelegate.gameState.legalStatus != gameState.legalStatus;
}

class ReticlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    
    final center = Offset(size.width / 2, size.height / 2);
    
    // Прицел - крест
    final crossSize = 20.0;
    canvas.drawLine(
      Offset(center.dx - crossSize, center.dy),
      Offset(center.dx + crossSize, center.dy),
      paint,
    );
    canvas.drawLine(
      Offset(center.dx, center.dy - crossSize),
      Offset(center.dx, center.dy + crossSize),
      paint,
    );
    
    // Круг прицела
    canvas.drawCircle(center, 30, paint);
    canvas.drawCircle(center, 15, paint);
    
    // Углы прицела
    final cornerSize = 10.0;
    final cornerOffset = 25.0;
    
    // Левый верхний
    canvas.drawLine(
      Offset(center.dx - cornerOffset, center.dy - cornerOffset),
      Offset(center.dx - cornerOffset + cornerSize, center.dy - cornerOffset),
      paint,
    );
    canvas.drawLine(
      Offset(center.dx - cornerOffset, center.dy - cornerOffset),
      Offset(center.dx - cornerOffset, center.dy - cornerOffset + cornerSize),
      paint,
    );
    
    // Правый верхний
    canvas.drawLine(
      Offset(center.dx + cornerOffset, center.dy - cornerOffset),
      Offset(center.dx + cornerOffset - cornerSize, center.dy - cornerOffset),
      paint,
    );
    canvas.drawLine(
      Offset(center.dx + cornerOffset, center.dy - cornerOffset),
      Offset(center.dx + cornerOffset, center.dy - cornerOffset + cornerSize),
      paint,
    );
    
    // Левый нижний
    canvas.drawLine(
      Offset(center.dx - cornerOffset, center.dy + cornerOffset),
      Offset(center.dx - cornerOffset + cornerSize, center.dy + cornerOffset),
      paint,
    );
    canvas.drawLine(
      Offset(center.dx - cornerOffset, center.dy + cornerOffset),
      Offset(center.dx - cornerOffset, center.dy + cornerOffset - cornerSize),
      paint,
    );
    
    // Правый нижний
    canvas.drawLine(
      Offset(center.dx + cornerOffset, center.dy + cornerOffset),
      Offset(center.dx + cornerOffset - cornerSize, center.dy + cornerOffset),
      paint,
    );
    canvas.drawLine(
      Offset(center.dx + cornerOffset, center.dy + cornerOffset),
      Offset(center.dx + cornerOffset, center.dy + cornerOffset - cornerSize),
      paint,
    );
  }
  
  @override
  bool shouldRepaint(ReticlePainter oldDelegate) => false;
}
