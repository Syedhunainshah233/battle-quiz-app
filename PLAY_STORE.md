# Play Store checklist

1. **Signing (one time):** repo Settings > Secrets and variables > Actions > New secret:
   - `KEYSTORE_BASE64` = contents of `upload.b64` (given to you privately)
   - `KEYSTORE_PASSWORD` = the keystore password (given to you privately)
   Keep `upload.jks` safe. Never commit it. After that every build also makes `app-release.aab` (Release assets).
2. Package name: `com.battlequiz.battle_quiz`.
3. Privacy policy URL: https://syedhunainshah233.github.io/battle-quiz-app/privacy-policy.html (enable GitHub Pages first).
4. Real AdMob IDs are already in `lib/config.dart` and the workflow. Unity Ads runs through AdMob mediation groups (Banner, Interstitial, Rewarded).
5. Data Safety form: ads partners (AdMob, Unity) collect advertising ID, IP, device info; no account, no personal data.
6. Content rating: quiz/trivia, no violence shown. Target age 13+. Ads: "Contains ads" = yes.
7. Store listing: use a neutral icon/screenshots; do not use game logos or the words "Free UC" / "Reward".
