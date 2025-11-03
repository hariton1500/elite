import 'package:elite/models/ship.dart';
import 'package:elite/models/star_system.dart';

class GameState {
  Ship ship;
  int credits;
  int fuel;
  int shields;
  int energy;
  StarSystem currentSystem;
  Map<String, int> cargo;
  int killCount;
  int legalStatus; // 0 = clean, >0 = wanted
  
  GameState({
    required this.ship,
    required this.credits,
    required this.fuel,
    required this.shields,
    required this.energy,
    required this.currentSystem,
    required this.cargo,
    this.killCount = 0,
    this.legalStatus = 0,
  });
  
  int get cargoUsed => cargo.values.fold(0, (sum, count) => sum + count);
  int get cargoSpace => ship.cargoCapacity - cargoUsed;
  
  bool canBuy(String commodity, int quantity) {
    if (cargoSpace < quantity) return false;
    final price = currentSystem.prices[commodity] ?? 0;
    return credits >= price * quantity;
  }
  
  void buy(String commodity, int quantity) {
    if (!canBuy(commodity, quantity)) return;
    final price = currentSystem.prices[commodity] ?? 0;
    credits -= price * quantity;
    cargo[commodity] = (cargo[commodity] ?? 0) + quantity;
  }
  
  bool canSell(String commodity, int quantity) {
    return (cargo[commodity] ?? 0) >= quantity;
  }
  
  void sell(String commodity, int quantity) {
    if (!canSell(commodity, quantity)) return;
    final price = currentSystem.prices[commodity] ?? 0;
    credits += price * quantity;
    cargo[commodity] = (cargo[commodity] ?? 0) - quantity;
    if (cargo[commodity] == 0) cargo.remove(commodity);
  }
  
  void refuel(int amount) {
    final cost = amount * 2;
    if (credits >= cost && fuel < ship.maxFuel) {
      final needed = ship.maxFuel - fuel;
      final toRefuel = amount > needed ? needed : amount;
      credits -= toRefuel * 2;
      fuel += toRefuel;
    }
  }
  
  void regenerateEnergy(double deltaTime) {
    // Восстанавливаем энергию со скоростью 15 единиц в секунду
    const double regenerationRate = 15.0; // единиц в секунду
    if (energy < ship.maxEnergy) {
      energy = (energy + regenerationRate * deltaTime).round().clamp(0, ship.maxEnergy);
    }
  }
  
  static GameState newGame() {
    return GameState(
      ship: Ship.cobraMkIII,
      credits: 1000,
      fuel: 35,
      shields: 100,
      energy: 100,
      currentSystem: StarSystem.generate('Lave'),
      cargo: {},
    );
  }
}
