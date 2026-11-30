# UC Quiz Reward - Earn UC (Flutter, Android)

A quiz game about weapons, ammo, armor and vehicles. **This is only a quiz game.** UC are fake game points with no real value (stated in the Privacy Policy, Terms and Disclaimer).

## Game
- Quiz = 10 random questions, with pictures. A 5-minute wait follows each quiz.
- Finish a quiz = 1 UC. Watch a rewarded ad = 1 UC.
- Shop: badges for 660 / 1500 / 5000 UC.
- Ads: Google AdMob (banner top + bottom, app-open, interstitial at quiz start and end, rewarded) with Unity Ads through AdMob mediation.

## Build
GitHub Actions (`Build APK`) builds the APK on every push and publishes it in Releases. With the secrets `KEYSTORE_BASE64` and `KEYSTORE_PASSWORD` set, it also builds a signed `app-release.aab` for Google Play.

## Legal pages (GitHub Pages, folder /docs)
- Privacy Policy: https://syedhunainshah233.github.io/battle-quiz-app/privacy-policy.html
- Terms: https://syedhunainshah233.github.io/battle-quiz-app/terms.html
- Disclaimer: https://syedhunainshah233.github.io/battle-quiz-app/disclaimer.html

Edit the text only in `tools/gen_legal.py`, then run `python3 tools/gen_legal.py`.

## More
See `PLAY_STORE.md` and `STORE_LISTING.md`.
