# Battle Quiz (Flutter Android)

PUBG ki guns, ammo, armor/suit aur gaariyon ka quiz. Unofficial fan-made app.

## Flow
- Quiz: 10 random sawal (har baar naye), har sawal par 15 second
- Quiz poora karo -> 1 rewarded ad dekho -> **1 UC**
- Quiz ke baad **5 minute** ka intezar, phir naya random quiz
- Home par "Watch Ad" button: 1 ad = 1 UC (30 second gap)
- Minimum withdrawal **660 UC**; request ke baad "3-5 din" ka message; status: Processing / Paid / Rejected
- Settings: User ID, requests, Privacy Policy, Terms, Disclaimer, contact, data delete request
- Ads: AdMob (banner, interstitial, rewarded) + Unity Ads (backup)

## Files
- `lib/config.dart`: reward, cooldown, minimum withdraw, ad IDs, email
- `lib/data/game_data.dart`: guns, ammo, armor, vehicles ka data
- `lib/data/question_bank.dart`: sawal banane ka engine
- `IMAGE_LIST.md`: kaun si image kis naam se `assets/images/` mein rakhni hai
- `tools/gen_legal.py`: Privacy/Terms/Disclaimer ka text (app + `docs/` website pages)
- `firestore.rules`: Firebase security rules

## APK banana
GitHub -> Actions -> **Build APK** -> Run workflow. Khatam hone par Releases mein `app-release.apk`.

## Firebase / Ads
1. Firebase project, Anonymous login ON, Firestore rules = `firestore.rules`
2. `google-services.json` ko repo mein `android-config/google-services.json` par rakhein
3. `config.dart` mein apne AdMob aur Unity IDs
4. Withdrawals: Firestore `withdrawals` collection mein `status` ko `paid` ya `rejected` karein

## Privacy Policy URL (Play Store ke liye)
`docs/` folder GitHub Pages se publish hota hai:
https://syedhunainshah233.github.io/battle-quiz-app/privacy-policy.html
