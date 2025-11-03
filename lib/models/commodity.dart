class Commodity {
  final String name;
  final int basePrice;
  final int averagePrice;
  
  Commodity({
    required this.name,
    required this.basePrice,
    required this.averagePrice,
  });
  
  int getPrice(int techLevel, int government) {
    // Simplified price calculation based on tech level and government
    double multiplier = 1.0 + (techLevel * 0.1) - (government * 0.05);
    return (averagePrice * multiplier).round();
  }
}

class Commodities {
  static final List<Commodity> all = [
    Commodity(name: 'Food', basePrice: 1, averagePrice: 10),
    Commodity(name: 'Textiles', basePrice: 2, averagePrice: 20),
    Commodity(name: 'Radioactives', basePrice: 3, averagePrice: 35),
    Commodity(name: 'Slaves', basePrice: 4, averagePrice: 50),
    Commodity(name: 'Liquor/Wines', basePrice: 5, averagePrice: 80),
    Commodity(name: 'Luxuries', basePrice: 6, averagePrice: 200),
    Commodity(name: 'Narcotics', basePrice: 7, averagePrice: 350),
    Commodity(name: 'Computers', basePrice: 8, averagePrice: 65),
    Commodity(name: 'Machinery', basePrice: 9, averagePrice: 150),
    Commodity(name: 'Alloys', basePrice: 10, averagePrice: 100),
    Commodity(name: 'Firearms', basePrice: 11, averagePrice: 125),
    Commodity(name: 'Furs', basePrice: 12, averagePrice: 250),
    Commodity(name: 'Minerals', basePrice: 13, averagePrice: 50),
    Commodity(name: 'Gold', basePrice: 14, averagePrice: 500),
    Commodity(name: 'Platinum', basePrice: 15, averagePrice: 600),
    Commodity(name: 'Gem-Stones', basePrice: 16, averagePrice: 800),
  ];
}
