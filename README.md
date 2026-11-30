# UC Quiz Reward - Earn UC (Flutter Android)

A quiz game about weapons, ammo, armor and vehicles. **This is only a quiz game.** (UC are fake points; this is stated in the Privacy/Terms/Disclaimer pages only.)

## Flow
- Quiz: 10 random questions (new every time), 15 seconds each
- Finish a quiz = **1 UC**. Watch a rewarded ad = **1 UC** (home button, or bonus on the result screen)
- After every quiz: **5 minute** wait, then a new random quiz
- Shop: fun badges for **660 / 1500 / 5000 UC** 
- Settings: shop, stats, reset progress, Privacy Policy, Terms, Disclaimer, contact
- Ads: AdMob (banner, interstitial, rewarded) + Unity Ads (backup)
- No account, no server: everything is saved on the phone

## Files
- `lib/config.dart`: rewards, cooldown, shop prices, email, ad IDs
- `lib/data/game_data.dart`: guns, ammo, armor, vehicles data
- `lib/data/question_bank.dart`: question engine
- `IMAGE_LIST.md`: which image goes under which name in `assets/images/`
- `tools/gen_legal.py`: Privacy / Terms / Disclaimer text (app + `docs/` web pages)

## Build the APK
GitHub -> Actions -> **Build APK** -> Run workflow. When done, find `app-release.apk` under Releases.

## Privacy Policy URL (for Play Store)
Enable GitHub Pages (Settings -> Pages -> branch `main`, folder `/docs`):
https://syedhunainshah233.github.io/battle-quiz-app/privacy-policy.html
