import 'dart:math';

import 'package:flutter/services.dart';

import 'game_data.dart';

enum QuizCategory { guns, ammo, armor, items, vehicles, mixed }

extension QuizCategoryInfo on QuizCategory {
  String get title => switch (this) {
        QuizCategory.guns => 'Guns',
        QuizCategory.ammo => 'Ammo',
        QuizCategory.armor => 'Armor & Suit',
        QuizCategory.items => 'Items & Gameplay',
        QuizCategory.vehicles => 'Vehicles',
        QuizCategory.mixed => 'Mixed Challenge',
      };
  String get emoji => switch (this) {
        QuizCategory.guns => '🔫',
        QuizCategory.ammo => '🎯',
        QuizCategory.armor => '🛡️',
        QuizCategory.items => '🎒',
        QuizCategory.vehicles => '🚙',
        QuizCategory.mixed => '🔥',
      };
}

class Question {
  final QuizCategory category;
  final String text;
  final List<String> options;
  final int answer;
  final String? imageKey;
  final String? imageLabel;

  /// true = tasveer hi sawal hai (naam chhupana hai).
  final bool identify;

  const Question(this.category, this.text, this.options, this.answer,
      {this.imageKey, this.imageLabel, this.identify = false});

  String get key => '$text|${options[answer]}';
}

/// Sawalon ka bank. Sawal game_data se khud banate hain, har quiz naya/random.
/// Tasveerein assets/images/<id>.png (ya webp/jpg) mein rakhein; na hon to placeholder dikhta hai.
class QuestionBank {
  QuestionBank._();

  static final _rng = Random();
  static final Map<String, String> _images = {};
  static final List<String> _recent = [];

  static Future<void> init() async {
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      const prefix = 'assets/images/';
      for (final path in manifest.listAssets()) {
        if (!path.startsWith(prefix)) continue;
        final file = path.substring(prefix.length);
        final dot = file.lastIndexOf('.');
        if (dot <= 0) continue;
        final ext = file.substring(dot + 1).toLowerCase();
        if (!const ['png', 'jpg', 'jpeg', 'webp'].contains(ext)) continue;
        _images[file.substring(0, dot).toLowerCase()] = path;
      }
    } catch (_) {
      // koi tasveer nahi: placeholder chalega
    }
  }

  static String? imagePath(String key) => _images[key.toLowerCase()];
  static bool hasImage(String key) => _images.containsKey(key.toLowerCase());
  static String ammoKey(String ammo) => 'ammo_${slug(ammo)}';

  // ------------------------------------------------------------ builders
  static Question _mc(
    QuizCategory c,
    String text,
    String correct,
    Iterable<String> pool, {
    String? imageKey,
    String? label,
    bool identify = false,
  }) {
    final wrong = pool.toSet().difference({correct}).toList()..shuffle(_rng);
    final opts = [correct, ...wrong.take(3)]..shuffle(_rng);
    return Question(c, text, opts, opts.indexOf(correct),
        imageKey: imageKey, imageLabel: label, identify: identify);
  }

  static Question _fixed(
      QuizCategory c, String text, String correct, List<String> wrong,
      {String? imageKey, String? label}) {
    final opts = [correct, ...wrong]..shuffle(_rng);
    return Question(c, text, opts, opts.indexOf(correct),
        imageKey: imageKey, imageLabel: label);
  }

  // ------------------------------------------------------------ guns
  static List<Question> _guns() {
    const c = QuizCategory.guns;
    final qs = <Question>[];
    final typed =
        weapons.where((w) => w.type != null && w.type != tSpecial).toList();

    for (final w in [...typed, ...throwables]) {
      qs.add(_mc(c, '${w.name} kis category ki weapon hai?', w.type!,
          weaponTypes,
          imageKey: w.id, label: w.name));
    }
    for (final w in [...weapons, ...throwables]) {
      if (!hasImage(w.id)) continue;
      final same = [...weapons, ...throwables]
          .where((x) => x.type == w.type && x.name != w.name)
          .map((x) => x.name)
          .toList();
      final pool = same.length >= 3 ? same : weapons.map((x) => x.name);
      qs.add(_mc(c, 'Tasveer dekho: yeh kaunsi weapon hai?', w.name, pool,
          imageKey: w.id, identify: true));
    }
    return qs;
  }

  // ------------------------------------------------------------ ammo
  static List<Question> _ammo() {
    const c = QuizCategory.ammo;
    final qs = <Question>[];
    final withAmmo = weapons.where((w) => w.ammo != null).toList();

    for (final w in withAmmo) {
      qs.add(_mc(c, '${w.name} kaunsi ammo use karti hai?', w.ammo!, ammoTypes,
          imageKey: w.id, label: w.name));
    }
    for (final a in ammoTypes) {
      final users = withAmmo.where((w) => w.ammo == a).toList()..shuffle(_rng);
      final others = withAmmo.where((w) => w.ammo != a).map((w) => w.name);
      for (var i = 0; i < min(2, users.length); i++) {
        qs.add(_mc(c, 'Inmein se kaunsi weapon $a ammo use karti hai?',
            users[i].name, others,
            imageKey: ammoKey(a), label: a));
      }
      if (hasImage(ammoKey(a))) {
        qs.add(_mc(c, 'Tasveer dekho: yeh kaunsi ammo hai?', a, ammoTypes,
            imageKey: ammoKey(a), identify: true));
      }
    }
    return qs;
  }

  // ------------------------------------------------------------ armor
  static List<Question> _armor() {
    const c = QuizCategory.armor;
    final qs = <Question>[];
    for (final a in armors) {
      if (a.reduction != null) {
        qs.add(_mc(c, '${a.name} kitna damage reduction deta hai?',
            a.reduction!, reductionPool,
            imageKey: a.id, label: a.name));
      }
      if (a.durability != null) {
        qs.add(_mc(c, '${a.name} ki durability kitni hai?', a.durability!,
            durabilityPool,
            imageKey: a.id, label: a.name));
      }
      final base = a.name.split(' (').first;
      if (a.level != null &&
          armors.where((x) => x.name.split(' (').first == base).length == 1) {
        qs.add(_mc(c, '$base kis level ka gear hai?', 'Level ${a.level}',
            const ['Level 1', 'Level 2', 'Level 3'],
            imageKey: a.id, label: base));
      }
      if (a.capacity != null) {
        qs.add(_mc(c, '${a.name} kitni capacity barhata hai?', a.capacity!,
            capacityPool,
            imageKey: a.id, label: a.name));
      }
      if (hasImage(a.id)) {
        final same =
            armors.where((x) => x.slot == a.slot && x.name != a.name).toList();
        qs.add(_mc(
            c,
            'Tasveer dekho: yeh kaunsa ${a.slot == 'backpack' ? 'backpack' : a.slot} hai?',
            a.name,
            same.map((x) => x.name),
            imageKey: a.id,
            identify: true));
      }
    }
    qs.addAll([
      _fixed(c, 'Sab se zyada damage reduction wala helmet kaunsa hai?',
          'Spetsnaz Helmet (Level 3)', [
        'Motorcycle Helmet (Level 1)',
        'Military Helmet (Level 2)',
        'Police Vest (Level 1)'
      ]),
      _fixed(c, 'Sab se zyada damage reduction wala vest kaunsa hai?',
          'Military Vest (Level 3)', [
        'Police Vest (Level 1)',
        'Police Vest (Level 2)',
        'Motorcycle Helmet (Level 1)'
      ]),
      _fixed(c, 'Sab se zyada capacity kaunsa backpack deta hai?',
          'Backpack (Level 3)',
          ['Backpack (Level 1)', 'Backpack (Level 2)', 'Utility Belt']),
    ]);
    return qs;
  }

  // ------------------------------------------------------------ items & fun
  static List<Question> _items() {
    const c = QuizCategory.items;
    return [
      _fixed(c, 'Med Kit health ko zyada se zyada kahan tak bharta hai?',
          '100%', ['50%', '75%', '25%']),
      _fixed(c, 'First Aid Kit health ko zyada se zyada kahan tak bharta hai?',
          '75%', ['50%', '100%', '25%']),
      _fixed(c, 'Bandage health ko zyada se zyada kahan tak bharta hai?',
          '75%', ['100%', '50%', '25%']),
      _fixed(c, 'Energy Drink, Painkiller aur Adrenaline Syringe kya barhate hain?',
          'Boost bar', ['Ammo', 'Armor', 'Bag space']),
      _fixed(c, 'Smoke Grenade ka asal kaam kya hai?',
          'Dhuan phaila kar chhupna', ['Zyada damage', 'Health barhana', 'Gaari theek karna'],
          imageKey: 'smoke_grenade', label: 'Smoke Grenade'),
      _fixed(c, 'Stun Grenade dushman ko kya karta hai?',
          'Kuch der andha aur behra', ['Aag laga deta hai', 'Health barhata hai', 'Gaari uraata hai'],
          imageKey: 'stun_grenade', label: 'Stun Grenade'),
      _fixed(c, 'Molotov Cocktail kya karta hai?',
          'Aag laga kar damage deta hai', ['Dhuan phailata hai', 'Dushman ko andha karta hai', 'Health barhata hai'],
          imageKey: 'molotov_cocktail', label: 'Molotov Cocktail'),
      _fixed(c, 'Frag Grenade kya karta hai?',
          'Dhamake se damage deta hai', ['Sirf dhuan karta hai', 'Health barhata hai', 'Awaaz band karta hai'],
          imageKey: 'frag_grenade', label: 'Frag Grenade'),
      _fixed(c, 'C4 ko kaise phatate hain?',
          'Remote se, jab chahein', ['Khud ba khud 1 second mein', 'Sirf goli lagne se', 'Phat hi nahi sakta'],
          imageKey: 'c4', label: 'C4'),
      _fixed(c, 'Blue zone ke bahar rehne par kya hota hai?',
          'Health kam hoti hai', ['Speed barhti hai', 'Kuch nahi hota', 'Ammo khatam hoti hai']),
      _fixed(c, 'Red zone mein kya hota hai?',
          'Bombing hoti hai', ['Health barhti hai', 'Gaariyan free milti hain', 'Kuch nahi hota']),
      _fixed(c, 'Match jeetne par screen par kya likha aata hai?',
          'Winner Winner Chicken Dinner',
          ['Game Over', 'Mission Passed', 'Level Up']),
      _fixed(c, 'Compensator ka asal kaam kya hai?',
          'Recoil kam karna', ['Awaaz kam karna', 'Zoom barhana', 'Magazine barhana']),
      _fixed(c, 'Suppressor ka asal kaam kya hai?',
          'Awaaz aur muzzle flash kam karna', ['Recoil double karna', 'Zoom barhana', 'Health barhana']),
      _fixed(c, 'Extended Magazine se kya milta hai?',
          'Zyada goliyan', ['Zyada range', 'Zyada awaaz', 'Zyada health']),
      _fixed(c, 'Khane ke bartan jaisi kaunsi melee weapon hai?',
          'Pan', ['Crowbar', 'Sickle', 'Machete'],
          imageKey: 'pan', label: 'Pan'),
      _fixed(c, 'Kheti ke kaam aane wali kaunsi melee weapon hai?',
          'Sickle', ['Pan', 'Crowbar', 'Pickaxe'],
          imageKey: 'sickle', label: 'Sickle'),
    ];
  }

  // ------------------------------------------------------------ vehicles
  static List<Question> _vehicles() {
    const c = QuizCategory.vehicles;
    final qs = <Question>[];
    final two = vehicles.where((v) => v.twoWheel).map((v) => v.name).toList();
    for (final t in two) {
      qs.add(_mc(c, 'Inmein se kaunsi gaari do pahiye (2 wheel) ki hai?', t,
          confirmedCars));
    }
    for (final car in confirmedCars) {
      qs.add(_mc(c, 'Inmein se kaunsi gaari 4 pahiye wali car/truck hai?', car,
          two));
    }
    for (final v in vehicles) {
      if (!hasImage(v.id)) continue;
      qs.add(_mc(c, 'Tasveer dekho: yeh kaunsi gaari hai?', v.name,
          vehicles.map((x) => x.name),
          imageKey: v.id, identify: true));
    }
    return qs;
  }

  // ------------------------------------------------------------ public
  static List<Question> _poolFor(QuizCategory c) => switch (c) {
        QuizCategory.guns => _guns(),
        QuizCategory.ammo => _ammo(),
        QuizCategory.armor => _armor(),
        QuizCategory.items => _items(),
        QuizCategory.vehicles => _vehicles(),
        QuizCategory.mixed => [
            ..._guns(),
            ..._ammo(),
            ..._armor(),
            ..._items(),
            ..._vehicles(),
          ],
      };

  /// Random [count] sawal. Pichle quizzes ke sawal jahan tak ho dobara nahi aate.
  static List<Question> build(QuizCategory category, int count) {
    final seen = <String>{};
    final pool = _poolFor(category).where((q) => seen.add(q.key)).toList()
      ..shuffle(_rng);
    final fresh = pool.where((q) => !_recent.contains(q.key)).toList();
    final picked = (fresh.length >= count ? fresh : pool).take(count).toList();
    _recent.addAll(picked.map((q) => q.key));
    if (_recent.length > 60) _recent.removeRange(0, _recent.length - 60);
    return picked;
  }
}
