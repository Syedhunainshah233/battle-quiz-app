/// Game info data.
/// Weapon/vehicle ke naam aur categories: pubg.com/en/game-info (weapons, vehicles pages).
/// Ammo aur armor ki detail pubg.com par nahi hai; wo public wiki pages se li gayi hai
/// (pubg.wiki.gg, pubg.fandom.com). Game patches se kuch badal sakta hai.

String slug(String s) => s
    .toLowerCase()
    .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
    .replaceAll(RegExp(r'^_+|_+$'), '');

// ---- Weapon categories (pubg.com ke labels) ----
const tAR = 'Assault Rifle (AR)';
const tDMR = 'DMR';
const tSMG = 'SMG';
const tSR = 'Sniper Rifle (SR)';
const tSG = 'Shotgun';
const tHG = 'Handgun';
const tMelee = 'Melee';
const tThrow = 'Throwable';
const tSpecial = 'Special weapon (ETC)';

const weaponTypes = [tAR, tDMR, tSMG, tSR, tSG, tHG, tMelee, tThrow];

// ---- Ammo ----
const a556 = '5.56mm';
const a762 = '7.62mm';
const a9 = '9mm';
const a45 = '.45 ACP';
const a12 = '12 Gauge';
const a300 = '.300 Magnum';
const a40 = '40mm';
const aBolt = 'Crossbow Bolt';

const ammoTypes = [a556, a762, a9, a45, a12, a300, a40, aBolt];

class Gear {
  final String name;
  final String group; // weapon / throwable / vehicle
  final String? type;
  final String? ammo;
  final bool twoWheel;

  const Gear.w(this.name, this.type, [this.ammo])
      : group = 'weapon',
        twoWheel = false;
  const Gear.t(this.name)
      : group = 'throwable',
        type = tThrow,
        ammo = null,
        twoWheel = false;
  const Gear.v(this.name, {this.twoWheel = false})
      : group = 'vehicle',
        type = null,
        ammo = null;

  String get id => slug(name);
}

const weapons = <Gear>[
  // AR
  Gear.w('M16A4', tAR, a556),
  Gear.w('M416', tAR, a556),
  Gear.w('SCAR-L', tAR, a556),
  Gear.w('G36C', tAR, a556),
  Gear.w('QBZ', tAR, a556),
  Gear.w('K2', tAR, a556),
  Gear.w('AUG', tAR, a556),
  Gear.w('FAMAS', tAR, a556),
  Gear.w('AKM', tAR, a762),
  Gear.w('Beryl M762', tAR, a762),
  Gear.w('Mk47 Mutant', tAR, a762),
  Gear.w('Groza', tAR, a762),
  Gear.w('ACE32', tAR, a762),
  // DMR
  Gear.w('Mini14', tDMR, a556),
  Gear.w('Mk12', tDMR, a556),
  Gear.w('SKS', tDMR, a762),
  Gear.w('SLR', tDMR, a762),
  Gear.w('Mk14', tDMR, a762),
  Gear.w('VSS', tDMR, a9),
  Gear.w('Dragunov', tDMR, a762),
  // SMG
  Gear.w('Tommy Gun', tSMG, a45),
  Gear.w('UMP', tSMG, a45),
  Gear.w('Micro UZI', tSMG, a9),
  Gear.w('Vector', tSMG, a9),
  Gear.w('MP5K', tSMG, a9),
  Gear.w('MP9', tSMG, a9),
  Gear.w('P90', tSMG),
  Gear.w('JS9', tSMG),
  // SR
  Gear.w('Kar98k', tSR, a762),
  Gear.w('M24', tSR, a762),
  Gear.w('AWM', tSR, a300),
  Gear.w('Win94', tSR, a45),
  Gear.w('Lynx AMR', tSR),
  // Shotgun
  Gear.w('S12K', tSG, a12),
  Gear.w('S1897', tSG, a12),
  Gear.w('S686', tSG, a12),
  Gear.w('DBS', tSG, a12),
  Gear.w('Sawed-Off', tSG, a12),
  Gear.w('O12', tSG, a12),
  // Handgun
  Gear.w('P18C', tHG, a9),
  Gear.w('P92', tHG, a9),
  Gear.w('Skorpion', tHG, a9),
  Gear.w('Deagle', tHG, a45),
  Gear.w('R1895', tHG, a762),
  // Melee
  Gear.w('Crowbar', tMelee),
  Gear.w('Machete', tMelee),
  Gear.w('Pan', tMelee),
  Gear.w('Sickle', tMelee),
  Gear.w('Pickaxe', tMelee),
  // Special (ETC)
  Gear.w('M249', tSpecial, a556),
  Gear.w('MG3', tSpecial, a762),
  Gear.w('RPD', tSpecial),
  Gear.w('M79', tSpecial, a40),
  Gear.w('Crossbow', tSpecial, aBolt),
  Gear.w('Mortar', tSpecial),
  Gear.w('Panzerfaust', tSpecial),
  Gear.w('Stun Gun', tSpecial),
];

const throwables = <Gear>[
  Gear.t('Stun Grenade'),
  Gear.t('Frag Grenade'),
  Gear.t('Molotov Cocktail'),
  Gear.t('Sticky Bomb'),
  Gear.t('Smoke Grenade'),
  Gear.t('C4'),
  Gear.t('BZ Grenade'),
];

// ---- Armor / Suit ----
class Armor {
  final String name;
  final String slot; // helmet / vest / backpack
  final int? level;
  final String? reduction;
  final String? durability;
  final String? capacity;
  const Armor(this.name, this.slot,
      {this.level, this.reduction, this.durability, this.capacity});
  String get id => slug(name);
}

const armors = <Armor>[
  Armor('Motorcycle Helmet (Level 1)', 'helmet',
      level: 1, reduction: '30%', durability: '80'),
  Armor('Military Helmet (Level 2)', 'helmet',
      level: 2, reduction: '40%', durability: '150'),
  Armor('Spetsnaz Helmet (Level 3)', 'helmet',
      level: 3, reduction: '55%', durability: '230'),
  Armor('Police Vest (Level 1)', 'vest',
      level: 1, reduction: '30%', durability: '200'),
  Armor('Police Vest (Level 2)', 'vest',
      level: 2, reduction: '40%', durability: '220'),
  Armor('Military Vest (Level 3)', 'vest',
      level: 3, reduction: '55%', durability: '250'),
  Armor('Backpack (Level 1)', 'backpack', level: 1, capacity: '+150'),
  Armor('Backpack (Level 2)', 'backpack', level: 2, capacity: '+200'),
  Armor('Backpack (Level 3)', 'backpack', level: 3, capacity: '+250'),
  Armor('Utility Belt', 'backpack', capacity: '+50'),
];

const reductionPool = ['30%', '40%', '55%', '25%', '65%'];
const durabilityPool = ['80', '150', '230', '200', '220', '250'];
const capacityPool = ['+50', '+100', '+150', '+200', '+250'];

// ---- Vehicles (pubg.com/en/game-info/vehicles) ----
const vehicles = <Gear>[
  Gear.v('Buggy'),
  Gear.v('UAZ'),
  Gear.v('Dacia'),
  Gear.v('Coupe RB'),
  Gear.v('Motorbike', twoWheel: true),
  Gear.v('Dirt Bike', twoWheel: true),
  Gear.v('Pickup'),
  Gear.v('Quad'),
  Gear.v('Mirado'),
  Gear.v('Van'),
  Gear.v('Rony'),
  Gear.v('Scooter', twoWheel: true),
  Gear.v('Tukshai'),
  Gear.v('Zima'),
  Gear.v('Snowmobile'),
  Gear.v('Pony Coupe'),
  Gear.v('Porter'),
  Gear.v('Mountain Bike', twoWheel: true),
  Gear.v('Pillar Security Car'),
  Gear.v('Food Truck'),
  Gear.v('Airboat'),
  Gear.v('BRDM-2'),
  Gear.v('Blanc'),
  Gear.v('Pico Bus'),
];

/// Wo gaariyan jin ke 4 pahiye wale hone mein koi shak nahi.
const confirmedCars = [
  'Buggy', 'UAZ', 'Dacia', 'Coupe RB', 'Pickup', 'Van', 'Mirado',
  'Pony Coupe', 'Zima', 'Rony',
];
