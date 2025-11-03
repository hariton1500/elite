import 'package:flutter/material.dart';
import 'package:elite/models/game_state.dart';
import 'package:elite/models/star_system.dart';
import 'package:elite/screens/main_menu.dart';
import 'package:elite/screens/space_view.dart';
import 'package:elite/screens/market_screen.dart';
import 'package:elite/screens/combat_view.dart';
import 'package:elite/screens/help_screen.dart';

void main() {
  runApp(const EliteApp());
}

class EliteApp extends StatelessWidget {
  const EliteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Elite',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
        primaryColor: Colors.white,
      ),
      home: const GameScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late GameState _gameState;
  String _currentScreen = 'menu';

  @override
  void initState() {
    super.initState();
    _gameState = GameState.newGame();
  }

  void _handleMenuAction(String action) {
    setState(() {
      _currentScreen = action;
    });
  }

  void _goToMenu() {
    setState(() {
      _currentScreen = 'menu';
    });
  }

  Widget _buildCurrentScreen() {
    switch (_currentScreen) {
      case 'menu':
        return MainMenuScreen(
          gameState: _gameState,
          onMenuAction: _handleMenuAction,
        );
      case 'space':
        return SpaceView(
          gameState: _gameState,
          onMenuPressed: _goToMenu,
          onHelpPressed: () => _handleMenuAction('help'),
        );
      case 'combat':
        return CombatView(
          gameState: _gameState,
          onMenuPressed: _goToMenu,
          onHelpPressed: () => _handleMenuAction('help'),
        );
      case 'market':
        return MarketScreen(
          gameState: _gameState,
          onBack: _goToMenu,
        );
      case 'status':
        return StatusScreen(
          gameState: _gameState,
          onBack: _goToMenu,
        );
      case 'navigate':
        return _buildNavigateScreen();
      case 'help':
        return HelpScreen(onBack: _goToMenu);
      default:
        return MainMenuScreen(
          gameState: _gameState,
          onMenuAction: _handleMenuAction,
        );
    }
  }

  Widget _buildNavigateScreen() {
    final systems = ['Lave', 'Diso', 'Riedquat', 'Tibedied', 'Leesti', 'Orerve'];
    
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
                  'NAVIGATION',
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
                TextButton(
                  onPressed: _goToMenu,
                  child: const Text('BACK', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: systems.length,
              itemBuilder: (context, index) {
                final system = systems[index];
                final isCurrent = system == _gameState.currentSystem.name;
                return ListTile(
                  title: Text(
                    system,
                    style: TextStyle(
                      color: isCurrent ? Colors.yellow : Colors.white,
                    ),
                  ),
                  trailing: isCurrent
                      ? const Text('CURRENT', style: TextStyle(color: Colors.yellow))
                      : TextButton(
                          onPressed: () {
                            if (_gameState.fuel >= 5) {
                              setState(() {
                                _gameState.fuel -= 5;
                                _gameState.currentSystem = 
                                    StarSystem.generate(system);
                              });
                            }
                          },
                          child: const Text('JUMP', style: TextStyle(color: Colors.white)),
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildCurrentScreen(),
    );
  }
}