import 'dart:math';

import 'game_character.dart';
import 'super_ability.dart';
import 'boss.dart';
import 'rpg_game.dart';

abstract class Hero extends GameCharacter {
  SuperAbility _ability;

  Hero(super.health, super.damage, super.name, this._ability);

  SuperAbility get ability => _ability;

  void attack(Boss boss) {
    boss.health -= damage;
  }

  void applySuperPower(Boss boss, List<Hero> heroes);
}

class Warrior extends Hero {
  Warrior(int health, int damage, String name)
    : super(health, damage, name, SuperAbility.criticalDamage);

  @override
  void applySuperPower(Boss boss, List<Hero> heroes) {
    int crit = damage * (RpgGame.random.nextInt(5) + 2); // 2,3,4,5,6
    boss.health -= crit;
    print('Warrior $name hits critically: $crit');
  }
}

class Magic extends Hero {
  Magic(int health, int damage, String name)
    : super(health, damage, name, SuperAbility.boost);

  @override
  void applySuperPower(Boss boss, List<Hero> heroes) {
    // TODO: implement applySuperPower
  }
}

class Berserk extends Hero {
  int blockedDamage = 0;
  Berserk(int health, int damage, String name)
    : super(health, damage, name, SuperAbility.blockRevert);

  @override
  void applySuperPower(Boss boss, List<Hero> heroes) {
    boss.health -= blockedDamage;
    print('Berserk $name reverted: $blockedDamage');
  }
}

/// Лудоман — герой с непредсказуемой суперспособностью на основе кубиков.
/// Бросает два кубика (1–6):
///   - Если числа совпадают → наносит боссу урон равный произведению двух чисел.
///   - Если числа не совпадают → наносит урон (сумму чисел) случайному живому сокоманднику.
class Gambler extends Hero {
  Gambler(int health, int damage, String name)
      : super(health, damage, name, SuperAbility.gamble);

  @override
  void applySuperPower(Boss boss, List<Hero> heroes) {
    // Бросаем два кубика (значения от 1 до 6 включительно)
    int dice1 = RpgGame.random.nextInt(6) + 1;
    int dice2 = RpgGame.random.nextInt(6) + 1;

    print('Gambler $name бросает кубики: [$dice1] и [$dice2]');

    if (dice1 == dice2) {
      // Кубики совпали — наносим боссу урон = произведение
      int bossDamage = dice1 * dice2;
      boss.health -= bossDamage;
      print(
        'Gambler $name: кубики совпали! Босс получает урон: $dice1 × $dice2 = $bossDamage',
      );
    } else {
      // Кубики не совпали — наносим сумму случайному живому сокоманднику
      int totalDamage = dice1 + dice2;

      // Собираем список живых союзников (исключаем самого Лудомана)
      List<Hero> aliveTeammates =
          heroes.where((h) => h.isAlive() && h != this).toList();

      if (aliveTeammates.isEmpty) {
        // Нет живых сокомандников — промах
        print('Gambler $name: кубики не совпали, но нет живых союзников — промах!');
        return;
      }

      // Выбираем случайного живого сокомандника
      Hero unluckyHero =
          aliveTeammates[RpgGame.random.nextInt(aliveTeammates.length)];
      unluckyHero.health -= totalDamage;

      print(
        'Gambler $name: кубики не совпали! '
        '${unluckyHero.name} получает урон: $dice1 + $dice2 = $totalDamage',
      );
    }
  }
}

class Medic extends Hero {
  int healPoints;
  Medic(int health, int damage, String name, this.healPoints)
    : super(health, damage, name, SuperAbility.heal);

  @override
  void applySuperPower(Boss boss, List<Hero> heroes) {
    for (var hero in heroes) {
      if (hero.isAlive() && hero != this) {
        hero.health += healPoints;
      }
    }
  }
}
