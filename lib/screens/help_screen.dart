import 'package:flutter/material.dart';

class HelpScreen extends StatelessWidget {
  final VoidCallback onBack;
  
  const HelpScreen({
    super.key,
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
                  'SHIP CONTROLS',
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
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSection('MOVEMENT', [
                    'SWIPE/DRAG: Rotate camera view',
                    'A KEY: Pitch up (nose up)',
                    'Z KEY: Pitch down (nose down)',
                    'N KEY: Roll left (counter-clockwise)',
                    'M KEY: Roll right (clockwise)',
                    'W KEY: Increase speed (thrust forward)',
                    'Q KEY: Decrease speed (reverse/brake)',
                    'Speed has inertia and damping',
                    'Automatic rotation in space',
                  ]),
                  _buildSection('SPACE VIEW', [
                    'Explore the space around you',
                    'Use gestures to look around',
                    'Press MENU to return',
                  ]),
                  _buildSection('COMBAT', [
                    'SPACE: Fire laser',
                    'TAP: Fire laser (alternative)',
                    'Target enemies in range',
                    'Destroy enemies for credits',
                    'Each shot costs 5 energy',
                    'Watch your shields and energy',
                  ]),
                  _buildSection('TRADING', [
                    'MARKET: Buy and sell commodities',
                    'Prices vary by system',
                    'Buy low, sell high',
                    'Manage cargo space',
                  ]),
                  _buildSection('NAVIGATION', [
                    'NAVIGATE: Jump between systems',
                    'Each jump costs 5 fuel',
                    'Different systems have different prices',
                    'Plan your route carefully',
                  ]),
                  _buildSection('HUD ELEMENTS', [
                    'SHIELDS: Your protection (green/red)',
                    'ENERGY: Power level (cyan/orange)',
                    'FUEL: Jump capability',
                    'RADAR: Space scanner',
                    'RETICLE: Targeting crosshair',
                  ]),
                  _buildSection('STATUS', [
                    'CLEAN: No criminal record',
                    'WANTED: Police will attack',
                    'KILLS: Enemy ships destroyed',
                    'CREDITS: Your money',
                  ]),
                  _buildSection('TIPS', [
                    'Keep fuel above 5 for jumps',
                    'Refuel at stations',
                    'Trade commodities for profit',
                    'Avoid illegal activities',
                    'Upgrade your ship when possible',
                  ]),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildSection(String title, List<String> items) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              fontFamily: 'monospace',
            ),
          ),
          const SizedBox(height: 8),
          ...items.map((item) => Padding(
            padding: const EdgeInsets.only(left: 16, top: 4),
            child: Text(
              '• $item',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
                fontFamily: 'monospace',
              ),
            ),
          )),
        ],
      ),
    );
  }
}
