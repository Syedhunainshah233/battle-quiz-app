# Battle Quiz – Win UC (Flutter Android App)

PUBG guns, ammo, maps aur items ka quiz. Quiz pass karo → UC wallet mein → 100 UC par withdraw request.
Ads: **AdMob** (banner, interstitial, rewarded) + **Unity Ads** backup.

## Features
- 5 categories: Guns, Ammo, Maps, Items & Gameplay, Mixed (74 sawal)
- Har quiz 10 random sawal, har sawal par 15 second timer
- 6+ sahi = 2 UC, rewarded ad dekho to 4 UC
- Roz 10 reward quiz ki limit (cheating aur ads ke kharche se bachne ke liye)
- Wallet Firebase par, withdraw: 100 / 325 / 660 UC, Character ID ke saath
- Withdraw history: Pending / Paid / Rejected
- Firestore security rules: UC ko hack karke barhana mushkil

Saari settings `lib/config.dart` mein hain (reward, limit, ad IDs).

---

## Build karne ke steps

### 1. Flutter project banao
```bash
flutter create --org com.yourname battle_quiz_app
```
Phir is zip ka `lib/` folder aur `pubspec.yaml` us project mein copy kar ke replace kar do, aur phir:
```bash
flutter pub get
```

### 2. Firebase setup
1. https://console.firebase.google.com → New project
2. Android app add karo (package name wahi jo `--org` mein diya, jaise `com.yourname.battle_quiz_app`)
3. `google-services.json` download kar ke `android/app/` mein rakho
4. Authentication → Sign-in method → **Anonymous** ON karo
5. Firestore Database banao → Rules tab mein `firestore.rules` ka content paste karo → Publish
6. Google services Gradle plugin lagao:
   - `android/settings.gradle` (plugins block mein):
     `id "com.google.gms.google-services" version "4.4.2" apply false`
   - `android/app/build.gradle` (plugins block mein):
     `id "com.google.gms.google-services"`
7. `android/app/build.gradle` mein `minSdk = 23` rakho

### 3. AdMob setup
`android/app/src/main/AndroidManifest.xml` mein `<application>` ke andar:
```xml
<meta-data
    android:name="com.google.android.gms.ads.APPLICATION_ID"
    android:value="ca-app-pub-3940256099942544~3347511713"/>
```
(Yeh test App ID hai. AdMob account banne ke baad apna App ID lagao, aur `config.dart` mein apne banner, interstitial aur rewarded IDs.)

### 4. Unity Ads setup
https://dashboard.unity3d.com → Monetization → project banao → Android **Game ID** copy kar ke
`config.dart` mein `unityGameId` mein lagao. Release mein `unityTestMode = false`.

### 5. Run / APK
```bash
flutter run                      # phone connect kar ke test
flutter build apk --release      # APK
flutter build appbundle          # Play Store ke liye .aab
```

---

## UC kaise bhejein (Owner ka kaam)
1. Firebase Console → Firestore → `withdrawals` collection
2. `status: pending` wali request mein `playerId` aur `amount` dekho
3. Official top-up site/app se us Character ID par UC bhejo
4. Us document ka `status` badal kar `paid` karo (ghalat request ho to `rejected`)
   User ko app mein status nazar aa jayega.

> Note: UC packages 60 / 325 / 660 waghera mein aate hain, is liye withdraw options 100 / 325 / 660 rakhe hain.
> 100 UC wali request par aap 60+60 bhej sakte ho ya option badal sakte ho (`config.dart`).

## Play Store aur AdMob ke liye zaroori baatein
- **App ke naam, icon ya screenshots mein "PUBG" ya game ka logo use na karein.** Yeh Krafton ka trademark hai,
  aur Play Store aisi apps ko impersonation/IP ki wajah se reject ya remove kar deta hai. "Battle Quiz", "BR Gun Quiz" jaise naam rakhein.
- Store listing mein saaf likhein ke yeh **unofficial fan quiz** hai aur kisi game company se juri hui nahi.
- Reward ka hisaab saaf likhein (kitne quiz = kitne UC), aur jo withdrawal aaye wo **sach mein pay karein**.
  Jo apps reward ka wada kar ke pay nahi karti, unhe Play Store "deceptive behavior" mein ban kar deta hai aur AdMob account bhi band ho jata hai.
- AdMob mein users ko ads **click** karne par reward dena mana hai. Sirf rewarded video **dekhne** par reward theek hai (yeh app yehi karti hai).
- Privacy Policy URL zaroori hai (ads + Firebase ki wajah se).

## Production ke liye mazeed behtari (optional)
- Anonymous login ki jagah Google Sign-In, taake app delete karne par UC zaya na hon
- Reward ko Cloud Functions + Firebase App Check se verify karna (sab se mazboot anti-cheat)
- Sawal Firestore mein rakhna, taake update ke baghair naye sawal add hon
