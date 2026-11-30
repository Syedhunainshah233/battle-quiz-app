import 'dart:math';

enum QuizCategory { guns, ammo, maps, items, mixed }

extension QuizCategoryInfo on QuizCategory {
  String get title => switch (this) {
        QuizCategory.guns => 'Guns',
        QuizCategory.ammo => 'Ammo',
        QuizCategory.maps => 'Maps',
        QuizCategory.items => 'Items & Gameplay',
        QuizCategory.mixed => 'Mixed Challenge',
      };
  String get emoji => switch (this) {
        QuizCategory.guns => '🔫',
        QuizCategory.ammo => '🎯',
        QuizCategory.maps => '🗺️',
        QuizCategory.items => '🎒',
        QuizCategory.mixed => '🔥',
      };
}

class Question {
  final QuizCategory category;
  final String text;
  final List<String> options;
  final int answer; // options mein sahi jawab ka index
  const Question(this.category, this.text, this.options, this.answer);
}

const _g = QuizCategory.guns;
const _a = QuizCategory.ammo;
const _m = QuizCategory.maps;
const _i = QuizCategory.items;

const List<Question> allQuestions = [
  // ---------------- GUNS ----------------
  Question(_g, 'M416 kis type ki gun hai?', ['SMG', 'Assault Rifle', 'DMR', 'LMG'], 1),
  Question(_g, 'Kar98k kis type ki gun hai?', ['Bolt-action Sniper', 'Shotgun', 'Assault Rifle', 'Pistol'], 0),
  Question(_g, 'Classic mode mein AWM kahan se milti hai?', ['Floor loot', 'Airdrop', 'Shop', 'Military Base box'], 1),
  Question(_g, 'Vector kis category ki gun hai?', ['LMG', 'DMR', 'SMG', 'Sniper'], 2),
  Question(_g, 'S12K kis type ki gun hai?', ['Shotgun', 'SMG', 'Assault Rifle', 'Pistol'], 0),
  Question(_g, 'DP-28 kis category mein aati hai?', ['DMR', 'LMG', 'SMG', 'Shotgun'], 1),
  Question(_g, 'Mini14 kis type ki gun hai?', ['Assault Rifle', 'SMG', 'DMR', 'Bolt-action Sniper'], 2),
  Question(_g, 'UMP45 kis type ki gun hai?', ['SMG', 'LMG', 'DMR', 'Shotgun'], 0),
  Question(_g, 'Tommy Gun kis type ki gun hai?', ['Shotgun', 'SMG', 'Sniper', 'Assault Rifle'], 1),
  Question(_g, 'Beryl M762 kis type ki gun hai?', ['DMR', 'SMG', 'Assault Rifle', 'LMG'], 2),
  Question(_g, 'M249 kis type ki gun hai?', ['LMG', 'Assault Rifle', 'SMG', 'Sniper'], 0),
  Question(_g, 'DBS kis type ki gun hai?', ['SMG', 'Shotgun', 'DMR', 'Pistol'], 1),
  Question(_g, 'VSS mein pehle se kya laga hota hai?', ['Red dot', 'Suppressor aur scope', 'Extended mag', 'Grip'], 1),
  Question(_g, 'Pan ko peeche (back) rakhne ka kya faida hai?', ['Speed barhti hai', 'Peeche se goliyan rokta hai', 'Health barhti hai', 'Koi faida nahi'], 1),
  Question(_g, 'SLR kis category ki gun hai?', ['DMR', 'SMG', 'LMG', 'Shotgun'], 0),
  Question(_g, 'Flare Gun kis kaam aati hai?', ['Dushman ko jalana', 'Special airdrop mangwana', 'Andhera door karna', 'Vehicle repair'], 1),

  // ---------------- AMMO ----------------
  Question(_a, 'M416 kaunsi ammo use karti hai?', ['7.62mm', '5.56mm', '9mm', '.45 ACP'], 1),
  Question(_a, 'AKM kaunsi ammo use karti hai?', ['5.56mm', '9mm', '7.62mm', '12 Gauge'], 2),
  Question(_a, 'AWM kaunsi ammo use karti hai?', ['.300 Magnum', '7.62mm', '5.56mm', '.45 ACP'], 0),
  Question(_a, 'Kar98k kaunsi ammo use karti hai?', ['5.56mm', '7.62mm', '.300 Magnum', '9mm'], 1),
  Question(_a, 'UMP45 kaunsi ammo use karti hai?', ['9mm', '5.56mm', '.45 ACP', '7.62mm'], 2),
  Question(_a, 'S12K kaunsi ammo use karti hai?', ['12 Gauge', '9mm', '.45 ACP', '7.62mm'], 0),
  Question(_a, 'Uzi kaunsi ammo use karti hai?', ['.45 ACP', '9mm', '5.56mm', '7.62mm'], 1),
  Question(_a, 'Tommy Gun kaunsi ammo use karti hai?', ['9mm', '7.62mm', '.45 ACP', '5.56mm'], 2),
  Question(_a, 'SKS kaunsi ammo use karti hai?', ['7.62mm', '5.56mm', '.300 Magnum', '9mm'], 0),
  Question(_a, 'Mini14 kaunsi ammo use karti hai?', ['7.62mm', '5.56mm', '9mm', '12 Gauge'], 1),
  Question(_a, 'M24 kaunsi ammo use karti hai?', ['.300 Magnum', '5.56mm', '7.62mm', '.45 ACP'], 2),
  Question(_a, 'DP-28 kaunsi ammo use karti hai?', ['7.62mm', '5.56mm', '9mm', '.45 ACP'], 0),
  Question(_a, 'M249 kaunsi ammo use karti hai?', ['7.62mm', '5.56mm', '.45 ACP', '9mm'], 1),
  Question(_a, 'Win94 kaunsi ammo use karti hai?', ['7.62mm', '9mm', '.45 ACP', '5.56mm'], 2),
  Question(_a, 'Crossbow kya fire karta hai?', ['Bolts', '9mm', '12 Gauge', 'Arrows of fire'], 0),
  Question(_a, 'SCAR-L kaunsi ammo use karti hai?', ['7.62mm', '5.56mm', '9mm', '.45 ACP'], 1),
  Question(_a, 'Groza kaunsi ammo use karti hai?', ['5.56mm', '9mm', '7.62mm', '.300 Magnum'], 2),
  Question(_a, 'S1897 kaunsi ammo use karti hai?', ['12 Gauge', '.45 ACP', '9mm', '7.62mm'], 0),
  Question(_a, 'P1911 pistol kaunsi ammo use karti hai?', ['9mm', '.45 ACP', '7.62mm', '5.56mm'], 1),
  Question(_a, 'VSS kaunsi ammo use karti hai?', ['7.62mm', '5.56mm', '9mm', '.45 ACP'], 2),
  Question(_a, 'MK14 kaunsi ammo use karti hai?', ['7.62mm', '5.56mm', '.300 Magnum', '12 Gauge'], 0),
  Question(_a, 'AUG kaunsi ammo use karti hai?', ['7.62mm', '5.56mm', '9mm', '.45 ACP'], 1),

  // ---------------- MAPS ----------------
  Question(_m, 'Erangel map ka size kitna hai?', ['4x4 km', '6x6 km', '8x8 km', '2x2 km'], 2),
  Question(_m, 'Sanhok map ka size kitna hai?', ['4x4 km', '8x8 km', '6x6 km', '2x2 km'], 0),
  Question(_m, 'Livik map ka size kitna hai?', ['4x4 km', '2x2 km', '6x6 km', '8x8 km'], 1),
  Question(_m, 'Vikendi map ka size kitna hai?', ['8x8 km', '4x4 km', '6x6 km', '2x2 km'], 2),
  Question(_m, 'Miramar map ka mahaul kaisa hai?', ['Registan (desert)', 'Barf (snow)', 'Jungle', 'Shehar'], 0),
  Question(_m, 'Sanhok map ka mahaul kaisa hai?', ['Desert', 'Jungle', 'Snow', 'Pahar'], 1),
  Question(_m, 'Vikendi map ka mahaul kaisa hai?', ['Jungle', 'Desert', 'Barf (snow)', 'Island city'], 2),
  Question(_m, 'Pochinki kis map par hai?', ['Erangel', 'Miramar', 'Sanhok', 'Vikendi'], 0),
  Question(_m, 'Erangel ka Military Base kis island par hai?', ['Sanhok Island', 'Sosnovka Island', 'Paradise Island', 'Ruins Island'], 1),
  Question(_m, 'Pecado kis map par hai?', ['Erangel', 'Vikendi', 'Miramar', 'Livik'], 2),
  Question(_m, 'Bootcamp kis map par hai?', ['Sanhok', 'Erangel', 'Miramar', 'Vikendi'], 0),
  Question(_m, 'Paradise Resort kis map par hai?', ['Miramar', 'Sanhok', 'Erangel', 'Livik'], 1),
  Question(_m, 'Hacienda del Patrón kis map par hai?', ['Sanhok', 'Erangel', 'Miramar', 'Vikendi'], 2),
  Question(_m, 'Georgopol kis map par hai?', ['Erangel', 'Miramar', 'Vikendi', 'Sanhok'], 0),
  Question(_m, 'Cosmodrome kis map par hai?', ['Erangel', 'Vikendi', 'Miramar', 'Sanhok'], 1),
  Question(_m, 'Dino Park kis map par hai?', ['Sanhok', 'Miramar', 'Vikendi', 'Erangel'], 2),
  Question(_m, 'Classic maps mein sab se chhota map kaunsa hai?', ['Livik', 'Sanhok', 'Vikendi', 'Erangel'], 0),
  Question(_m, 'Game ka sab se pehla (original) map kaunsa hai?', ['Miramar', 'Erangel', 'Sanhok', 'Livik'], 1),
  Question(_m, 'School aur Rozhok kis map par hain?', ['Miramar', 'Sanhok', 'Erangel', 'Vikendi'], 2),
  Question(_m, 'Los Leones kis map par hai?', ['Miramar', 'Erangel', 'Sanhok', 'Vikendi'], 0),

  // ---------------- ITEMS & GAMEPLAY ----------------
  Question(_i, 'Classic match mein zyada se zyada kitne players hote hain?', ['50', '100', '64', '120'], 1),
  Question(_i, 'First Aid Kit health ko kahan tak bharti hai?', ['50', '100', '75', '60'], 2),
  Question(_i, 'Med Kit health ko kahan tak bharti hai?', ['100 (full)', '75', '50', '90'], 0),
  Question(_i, 'Bandage health ko zyada se zyada kahan tak bharti hai?', ['100', '75', '50', '25'], 1),
  Question(_i, 'Blue zone ke bahar rehne par kya hota hai?', ['Speed barhti hai', 'Kuch nahi', 'Health kam hoti hai', 'Ammo khatam'], 2),
  Question(_i, 'Red zone mein kya hota hai?', ['Bombing', 'Airdrop', 'Health barhti hai', 'Gaariyan milti hain'], 0),
  Question(_i, 'Kaunsa grenade dushman ko kuch der andha (blind) karta hai?', ['Smoke', 'Stun', 'Frag', 'Molotov'], 1),
  Question(_i, 'Smoke grenade kis kaam aata hai?', ['Damage', 'Heal', 'Cover / chupne ke liye', 'Speed'], 2),
  Question(_i, 'Molotov cocktail kya damage karta hai?', ['Aag (fire)', 'Blast', 'Blind', 'Koi nahi'], 0),
  Question(_i, 'Energy Drink aur Painkiller kya barhate hain?', ['Ammo', 'Boost bar', 'Armor', 'Bag space'], 1),
  Question(_i, 'Sab se mazboot helmet kaunsa hai (normal loot)?', ['Level 1', 'Level 2', 'Level 3', 'Sab barabar'], 2),
  Question(_i, 'Match jeetne par screen par kya likha aata hai?', ['Winner Winner Chicken Dinner', 'Victory Royale', 'Game Over', 'Mission Complete'], 0),
  Question(_i, 'Ghillie Suit kis kaam aata hai?', ['Speed', 'Ghaas mein chhupna', 'Health', 'Ammo store'], 1),
  Question(_i, 'Level 3 backpack kya deta hai?', ['Zyada armor', 'Zyada speed', 'Sab se zyada storage', 'Free airdrop'], 2),
  Question(_i, 'Kaunsa attachment gun ki awaaz kam karta hai?', ['Suppressor', 'Compensator', 'Flash Hider', 'Grip'], 0),
  Question(_i, 'Compensator ka asal kaam kya hai?', ['Awaaz kam', 'Recoil kam', 'Zoom', 'Mag barhana'], 1),
];

List<Question> buildQuiz(QuizCategory category, int count) {
  final pool = category == QuizCategory.mixed
      ? [...allQuestions]
      : allQuestions.where((q) => q.category == category).toList();
  pool.shuffle(Random());
  return pool.take(count).map(_shuffleOptions).toList();
}

Question _shuffleOptions(Question q) {
  final idx = List.generate(q.options.length, (i) => i)..shuffle(Random());
  return Question(
    q.category,
    q.text,
    [for (final i in idx) q.options[i]],
    idx.indexOf(q.answer),
  );
}
