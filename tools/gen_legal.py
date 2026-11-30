#!/usr/bin/env python3
"""Privacy Policy / Terms / Disclaimer ek jagah likhe hain.
Yeh script in se app ka Dart file (lib/data/legal_text.dart) aur website pages (docs/*.html) banati hai.
Email ya naam badalna ho to neeche EMAIL / APP_NAME badlein aur dobara chalayein:  python3 tools/gen_legal.py
"""
import html
import os

APP_NAME = "Battle Quiz"
EMAIL = "YOUR_EMAIL@gmail.com"
UPDATED = "30 November 2026"

PRIVACY = ("Privacy Policy", [
    ("Overview",
     "{APP} (\"the app\", \"we\", \"us\") is an unofficial fan-made quiz game about weapons, ammo and gear. "
     "This policy explains what information the app collects, why, and the choices you have. "
     "By using the app you agree to this policy."),
    ("Information we collect",
     "1. Anonymous account ID: when you open the app we create an anonymous account (Firebase Authentication). "
     "It has no name or email attached.\n"
     "2. Reward data: your UC reward balance, the total you have earned, and the time of your last reward.\n"
     "3. Withdrawal details you type in: your PUBG Character ID, your in-game name, the amount requested and the "
     "status of the request. We use this only to deliver your reward.\n"
     "4. Advertising and device data: our ad partners (Google AdMob and Unity Ads) automatically collect data such as "
     "your advertising ID, IP address, device model, operating system version and how you interact with ads. "
     "This is used to show ads, measure them and prevent fraud.\n"
     "5. Data on your device: a few settings (for example the quiz waiting timer) are stored locally on your phone."),
    ("How we use information",
     "To run the quiz, record and protect your rewards, process withdrawal requests, show ads that fund the app, "
     "detect cheating or abuse, and meet legal obligations. We do not use your data for anything unrelated."),
    ("Third-party services",
     "The app uses: Google Firebase (authentication and database) - https://firebase.google.com/support/privacy ; "
     "Google AdMob - https://policies.google.com/privacy ; Unity Ads - https://unity.com/legal/privacy-policy . "
     "These services have their own privacy policies and may collect data as described there."),
    ("Ads and your choices",
     "The app shows banner, interstitial and rewarded video ads. You can reset or delete your advertising ID or opt out of "
     "ad personalisation in your Android settings (Settings > Google > Ads). Where the law requires consent "
     "(for example in the EEA and UK) we ask for it before showing personalised ads."),
    ("Sharing of data",
     "We do not sell your personal data. We share data only with the service providers above, to run the app, "
     "or when the law requires it."),
    ("Data retention and deletion",
     "We keep your data while your account is active and as long as needed to pay rewards and prevent fraud. "
     "To have your data deleted, email us at {EMAIL} with your User ID (shown in Settings). "
     "We will delete it within 30 days, except records we must keep for fraud prevention or legal reasons."),
    ("Security",
     "Data is stored with Google Firebase using access rules. No method of storage is 100% secure, "
     "but we work to protect your information."),
    ("Children",
     "The app is not intended for children under 13 (or the minimum age set by your local law). "
     "We do not knowingly collect data from children. If you believe a child has used the app, contact us and we will delete the data."),
    ("International transfers",
     "Our service providers may process data on servers outside your country."),
    ("Changes to this policy",
     "We may update this policy. The date at the top shows the latest version. Continued use of the app means you accept the update."),
    ("Contact", "Questions or requests: {EMAIL}"),
])

TERMS = ("Terms & Conditions", [
    ("Acceptance",
     "By installing or using {APP} you agree to these terms. If you do not agree, please do not use the app. "
     "You must be at least 13 years old (or the age required by your local law)."),
    ("What this app is",
     "{APP} is an unofficial, fan-made quiz game. It is not the PUBG game and it is not affiliated with, endorsed by "
     "or sponsored by KRAFTON, Inc., PUBG Studios or Tencent. PUBG and BATTLEGROUNDS are trademarks of their owners. "
     "The quiz teaches facts about weapons, ammo and gear. Everything else in the app is for entertainment."),
    ("Rewards",
     "UC shown in the app are reward points of this app. They have no cash value and cannot be bought. "
     "You earn 1 UC each time you fully watch a rewarded ad. Reward amounts, limits and waiting times can change at any time."),
    ("Withdrawals",
     "The minimum withdrawal is 660 UC. You must enter your correct Character ID and in-game name. "
     "Approved requests are processed in {DAYS} days, but delays can happen. "
     "UC are delivered by the app owner, not by KRAFTON. We are not responsible for a wrong ID you entered, and "
     "delivered UC cannot be reversed. We may verify requests and reject or cancel any request that looks fraudulent."),
    ("Fair use",
     "You must not: use bots, scripts, emulators or multiple accounts to earn rewards; change your device clock; "
     "tamper with the app or its servers; or click ads to earn anything. "
     "If we find cheating we may remove your balance, reject withdrawals and block your account."),
    ("Ads",
     "The app is supported by ads. To get a reward you must watch the rewarded ad until it finishes. "
     "You are never required to click an ad."),
    ("Accuracy of content",
     "Quiz facts come from public game information and may become out of date after game updates. "
     "We do not guarantee that every answer is correct."),
    ("Changes and availability",
     "We may change, pause or stop the app, the rewards or these terms at any time. "
     "We will try to give notice of important changes inside the app."),
    ("Limitation of liability",
     "The app is provided \"as is\". To the extent the law allows, we are not liable for any loss arising from "
     "using the app, including delayed or failed rewards or ad content."),
    ("Intellectual property",
     "Game names, logos and trademarks belong to their respective owners and are used only to identify the game the quiz is about. "
     "The app's own code and design belong to the developer."),
    ("Contact", "Questions: {EMAIL}"),
])

DISCLAIMER = ("Disclaimer", [
    ("This is only a quiz game",
     "{APP} is a quiz about weapons, ammo and gear. It is not the PUBG game, and no real gameplay happens here."),
    ("Unofficial fan app",
     "This app is not affiliated with, endorsed by or sponsored by KRAFTON, Inc., PUBG Studios or Tencent. "
     "PUBG, BATTLEGROUNDS and UC are trademarks or service marks of their respective owners."),
    ("Funny and fictional parts",
     "Apart from the factual weapon, ammo and gear information, the rest of the app is for fun and entertainment."),
    ("About rewards",
     "UC in this app are reward points of the app owner. They are not issued by KRAFTON. "
     "Withdrawals are delivered by the app owner after checking, in {DAYS} days. See the Terms & Conditions for details."),
])

DOCS = {"privacy-policy": PRIVACY, "terms": TERMS, "disclaimer": DISCLAIMER}


def fill(t):
    return t.replace("{APP}", APP_NAME).replace("{EMAIL}", EMAIL).replace("{DAYS}", "3-5")


def dart_str(t):
    return '"""' + fill(t).replace("\\", "\\\\").replace("$", "\\$").replace('"""', "'''") + '"""'


def make_dart():
    out = ["// GENERATED by tools/gen_legal.py - haath se na badlein.\n",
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
           "<p>Unofficial fan-made quiz game about weapons, ammo and gear. Not affiliated with KRAFTON, Inc. or PUBG Studios.</p>%s</body></html>"
           % (html.escape(APP_NAME), CSS, html.escape(APP_NAME), nav))
    with open("docs/index.html", "w", encoding="utf-8") as f:
        f.write(idx)


if __name__ == "__main__":
    make_dart()
    make_html()
    print("ok")
