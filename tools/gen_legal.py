#!/usr/bin/env python3
"""Privacy Policy / Terms / Disclaimer are written once, here.
This script generates the app's Dart file (lib/data/legal_text.dart) and the website pages (docs/*.html).
To change the email or text: edit EMAIL / the text below and run:  python3 tools/gen_legal.py
"""
import html
import os

APP_NAME = "UC Quiz Reward - Earn UC"
EMAIL = "syedhunainshah120@gmail.com"
UPDATED = "30 November 2026"

PRIVACY = ("Privacy Policy", [
    ("Overview",
     "{APP} is only a quiz game. The \"UC\" you see in the app are fake game points with no real value. "
     "This policy explains what information the app uses and the choices you have. By using the app you agree to this policy."),
    ("No account, no personal details",
     "The app has no sign-up or login. We do not ask for your name, email, phone number, location or any other personal details."),
    ("Information used by the app",
     "1. Game data on your phone: your fake UC balance, badges, quiz statistics and the quiz waiting timer. "
     "This is stored only on your phone. We do not receive it.\n"
     "2. Advertising and device data: our ad partners (Google AdMob and Unity Ads) automatically collect data such as your "
     "advertising ID, IP address, device model, operating system version and how you interact with ads. "
     "This is used to show and measure ads and to prevent ad fraud."),
    ("How we use information",
     "To run the quiz, show ads that keep the app free, and keep the app working properly."),
    ("Third-party services",
     "The app uses Google AdMob - https://policies.google.com/privacy ; and Unity Ads - https://unity.com/legal/privacy-policy . "
     "These services have their own privacy policies and may collect data as described there."),
    ("Ads and your choices",
     "The app shows banner, interstitial and rewarded video ads. You can reset or delete your advertising ID, or opt out of "
     "ad personalisation, in your Android settings (Settings > Google > Ads). Where the law requires consent "
     "(for example in the EEA and UK) we ask for it before showing personalised ads."),
    ("Sharing of data",
     "We do not sell your data and we do not collect personal data ourselves. Ad partners may process the advertising data described above."),
    ("Deleting your data",
     "Your game data is on your phone only. You can erase it in Settings > Reset my progress, or by uninstalling the app. "
     "For data held by ad partners, please use the controls in your Android ad settings or contact them using the links above."),
    ("Children",
     "The app is not intended for children under 13 (or the minimum age set by your local law). "
     "We do not knowingly collect data from children."),
    ("Changes to this policy",
     "We may update this policy. The date at the top shows the latest version. Continued use of the app means you accept the update."),
    ("Contact", "Questions: {EMAIL}"),
])

TERMS = ("Terms & Conditions", [
    ("Acceptance",
     "By installing or using {APP} you agree to these terms. If you do not agree, please do not use the app. "
     "You must be at least 13 years old (or the age required by your local law)."),
    ("This is only a quiz game",
     "{APP} is only a quiz game. It is an unofficial fan-made app and is not affiliated with, endorsed by or sponsored by any game company. "
     "All game names and trademarks belong to their owners."),
    ("UC are fake",
     "UC in this app are fake game points, just for fun. They have no real value and cannot be exchanged for money, "
     "real in-game currency, gift cards or any prize. "
     "You earn 1 UC for finishing a quiz and 1 UC for watching a rewarded ad. "
     "UC can only be spent in the app's Shop on fun badges (660, 1500 and 5000 UC). "
     "Amounts, limits and waiting times can change at any time."),
    ("Fair use",
     "You must not use bots, scripts or emulators, change your device clock, or tamper with the app to earn UC or skip waiting times. "
     "You are never required to click an ad."),
    ("Ads",
     "The app is supported by ads. To get the ad reward you must watch the rewarded ad until it finishes."),
    ("Accuracy of content",
     "Quiz facts come from public game information and may become out of date after game updates. "
     "We do not guarantee that every answer is correct."),
    ("Changes and availability",
     "We may change, pause or stop the app, the rewards, the Shop or these terms at any time."),
    ("Limitation of liability",
     "The app is provided \"as is\". To the extent the law allows, we are not liable for any loss arising from "
     "using the app, including lost game points or ad content."),
    ("Intellectual property",
     "The app's own code and design belong to the developer. Third-party names and trademarks belong to their respective owners."),
    ("Contact", "Questions: {EMAIL}"),
])

DISCLAIMER = ("Disclaimer", [
    ("This is only a quiz game",
     "{APP} is only a quiz game. Nothing in it is real gameplay."),
    ("UC are fake",
     "UC in this app are fake points, just for fun. They have no real value and cannot be exchanged for real UC, money or prizes."),
    ("Unofficial fan app",
     "This app is not affiliated with, endorsed by or sponsored by any game company."),
    ("For fun",
     "Apart from the factual quiz information, the rest of the app is for fun and entertainment."),
])

DOCS = {"privacy-policy": PRIVACY, "terms": TERMS, "disclaimer": DISCLAIMER}


def fill(t):
    return t.replace("{APP}", APP_NAME).replace("{EMAIL}", EMAIL)


def dart_str(t):
    return '"""' + fill(t).replace("\\", "\\\\").replace("$", "\\$").replace('"""', "'''") + '"""'


def make_dart():
    out = ["// GENERATED by tools/gen_legal.py - do not edit by hand.\n",
           "class LegalSection {\n  final String heading;\n  final String body;\n  const LegalSection(this.heading, this.body);\n}\n\n",
           "class LegalDoc {\n  final String title;\n  final String updated;\n  final List<LegalSection> sections;\n  const LegalDoc(this.title, this.updated, this.sections);\n}\n\n"]
    names = {"privacy-policy": "privacyPolicy", "terms": "termsDoc", "disclaimer": "disclaimerDoc"}
    for key, (title, secs) in DOCS.items():
        out.append("const %s = LegalDoc(%s, %s, [\n" % (names[key], dart_str(title), dart_str(UPDATED)))
        for h, b in secs:
            out.append("  LegalSection(%s, %s),\n" % (dart_str(h), dart_str(b)))
        out.append("]);\n\n")
    with open("lib/data/legal_text.dart", "w", encoding="utf-8") as f:
        f.write("".join(out))


CSS = """body{font-family:system-ui,Segoe UI,Roboto,sans-serif;max-width:760px;margin:0 auto;padding:24px;
line-height:1.65;color:#1b1f27;background:#fafafa}h1{margin-bottom:0}h2{margin-top:28px;font-size:1.15rem}
.u{color:#667;margin-top:4px}p{white-space:pre-line}a{color:#b8650a}nav a{margin-right:14px}"""


def make_html():
    os.makedirs("docs", exist_ok=True)
    nav = ('<nav><a href="privacy-policy.html">Privacy Policy</a><a href="terms.html">Terms &amp; Conditions</a>'
           '<a href="disclaimer.html">Disclaimer</a></nav>')
    for key, (title, secs) in DOCS.items():
        body = "".join("<h2>%s</h2><p>%s</p>" % (html.escape(fill(h)), html.escape(fill(b))) for h, b in secs)
        page = ("<!doctype html><html lang='en'><head><meta charset='utf-8'><meta name='viewport' "
                "content='width=device-width,initial-scale=1'><title>%s - %s</title><style>%s</style></head><body>%s"
                "<h1>%s</h1><div class='u'>%s - last updated %s</div>%s</body></html>"
                % (html.escape(title), html.escape(APP_NAME), CSS, nav, html.escape(title), html.escape(APP_NAME), UPDATED, body))
        with open("docs/%s.html" % key, "w", encoding="utf-8") as f:
            f.write(page)
    idx = ("<!doctype html><html lang='en'><head><meta charset='utf-8'><meta name='viewport' "
           "content='width=device-width,initial-scale=1'><title>%s</title><style>%s</style></head><body><h1>%s</h1>"
           "<p>This is only a quiz game. UC are fake points for fun, with no real value.</p>%s</body></html>"
           % (html.escape(APP_NAME), CSS, html.escape(APP_NAME), nav))
    with open("docs/index.html", "w", encoding="utf-8") as f:
        f.write(idx)


if __name__ == "__main__":
    make_dart()
    make_html()
    print("ok")
