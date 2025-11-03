class Ship {
  final String name;
  final int cargoCapacity;
  final int maxFuel;
  final int maxShields;
  final int maxEnergy;
  final double maxSpeed;
  
  Ship({
    required this.name,
    required this.cargoCapacity,
    required this.maxFuel,
    required this.maxShields,
    required this.maxEnergy,
    required this.maxSpeed,
  });
  
  static final Ship cobraMkIII = Ship(
    name: 'Cobra Mk III',
    cargoCapacity: 20,
    maxFuel: 35,
    maxShields: 100,
    maxEnergy: 100,
    maxSpeed: 1.0,
  );
}
