import 'package:flutter/material.dart';
import 'package:elite/models/game_state.dart';

class MainMenuScreen extends StatelessWidget {
  final GameState gameState;
  final Function(String) onMenuAction;
  
  const MainMenuScreen({
    super.key,
    required this.gameState,
    required this.onMenuAction,
  });
  
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'ELITE',
            style: TextStyle(
              color: Colors.white,
              fontSize: 48,
              fontWeight: FontWeight.bold,
              letterSpacing: 4,
            ),
          ),
          const SizedBox(height: 40),
          _buildMenuButton('STATUS', () => onMenuAction('status')),
          _buildMenuButton('MARKET', () => onMenuAction('market')),
          _buildMenuButton('SPACE', () => onMenuAction('space')),
          _buildMenuButton('COMBAT', () => onMenuAction('combat')),
          _buildMenuButton('NAVIGATE', () => onMenuAction('navigate')),
          _buildMenuButton('HELP', () => onMenuAction('help')),
          const SizedBox(height: 40),
          Text(
            'Credits: ${gameState.credits}',
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
          Text(
            'System: ${gameState.currentSystem.name}',
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
        ],
      ),
    );
  }
  
  Widget _buildMenuButton(String label, VoidCallback onPressed) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: SizedBox(
        width: 200,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.grey[900],
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          child: Text(label),
        ),
      ),
    );
  }
}

class StatusScreen extends StatelessWidget {
  final GameState gameState;
  final VoidCallback onBack;
  
  const StatusScreen({
    super.key,
    required this.gameState,
    required this.onBack,
  });
  
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[900],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'STATUS',
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
                TextButton(
                  onPressed: onBack,
                  child: const Text('BACK', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatRow('Ship:', gameState.ship.name),
                  _buildStatRow('Credits:', '${gameState.credits}'),
                  _buildStatRow('Fuel:', '${gameState.fuel}/${gameState.ship.maxFuel}'),
                  _buildStatRow('Shields:', '${gameState.shields}/${gameState.ship.maxShields}'),
                  _buildStatRow('Energy:', '${gameState.energy}/${gameState.ship.maxEnergy}'),
                  _buildStatRow('Cargo:', '${gameState.cargoUsed}/${gameState.ship.cargoCapacity}'),
                  _buildStatRow('Current System:', gameState.currentSystem.name),
                  _buildStatRow('Tech Level:', '${gameState.currentSystem.techLevel}'),
                  _buildStatRow('Kills:', '${gameState.killCount}'),
                  _buildStatRow('Legal Status:', gameState.legalStatus == 0 ? 'Clean' : 'Wanted'),
                  const SizedBox(height: 20),
                  const Text('CARGO:', style: TextStyle(color: Colors.white, fontSize: 16)),
                  ...gameState.cargo.entries.map((entry) => 
                    Padding(
                      padding: const EdgeInsets.only(left: 16, top: 4),
                      child: Text(
                        '${entry.key}: ${entry.value}',
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 150,
            child: Text(label, style: const TextStyle(color: Colors.white)),
          ),
          Text(value, style: const TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }
}
