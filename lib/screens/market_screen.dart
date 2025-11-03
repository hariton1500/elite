import 'package:flutter/material.dart';
import 'package:elite/models/game_state.dart';
import 'package:elite/models/commodity.dart';

class MarketScreen extends StatelessWidget {
  final GameState gameState;
  final VoidCallback onBack;
  
  const MarketScreen({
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
                Text(
                  'MARKET: ${gameState.currentSystem.name}',
                  style: const TextStyle(color: Colors.white, fontSize: 18),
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
              child: Column(
                children: [
                  _buildInfoBar(context),
                  const Divider(color: Colors.white24),
                  ...Commodities.all.map((commodity) => 
                    _buildCommodityRow(context, commodity)
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildInfoBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Text('Credits: ${gameState.credits}', 
            style: const TextStyle(color: Colors.white)),
          Text('Cargo: ${gameState.cargoUsed}/${gameState.ship.cargoCapacity}',
            style: const TextStyle(color: Colors.white)),
          Text('Fuel: ${gameState.fuel}/${gameState.ship.maxFuel}',
            style: const TextStyle(color: Colors.white)),
        ],
      ),
    );
  }
  
  Widget _buildCommodityRow(BuildContext context, Commodity commodity) {
    final price = gameState.currentSystem.prices[commodity.name] ?? 0;
    final quantity = gameState.cargo[commodity.name] ?? 0;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              commodity.name,
              style: const TextStyle(color: Colors.white),
            ),
          ),
          Expanded(
            child: Text(
              '$price',
              style: const TextStyle(color: Colors.white),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            child: Text(
              '$quantity',
              style: const TextStyle(color: Colors.white),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.remove, color: Colors.white, size: 16),
                  onPressed: () {
                    if (gameState.canSell(commodity.name, 1)) {
                      gameState.sell(commodity.name, 1);
                      (context as Element).markNeedsBuild();
                    }
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.add, color: Colors.white, size: 16),
                  onPressed: () {
                    if (gameState.canBuy(commodity.name, 1)) {
                      gameState.buy(commodity.name, 1);
                      (context as Element).markNeedsBuild();
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
