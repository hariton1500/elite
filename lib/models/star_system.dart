import 'package:elite/models/commodity.dart';

class StarSystem {
  final String name;
  final int techLevel;
  final int government;
  final int economy;
  final Map<String, int> prices;
  
  StarSystem({
    required this.name,
    required this.techLevel,
    required this.government,
    required this.economy,
    required this.prices,
  });
  
  static StarSystem generate(String name) {
    // Simplified procedural generation
    final techLevel = (name.hashCode % 8).abs();
    final government = (name.hashCode % 7).abs();
    final economy = (name.hashCode % 8).abs();
    
    final prices = <String, int>{};
    for (var commodity in Commodities.all) {
      prices[commodity.name] = commodity.getPrice(techLevel, government);
    }
    
    return StarSystem(
      name: name,
      techLevel: techLevel,
      government: government,
      economy: economy,
      prices: prices,
    );
  }
}
