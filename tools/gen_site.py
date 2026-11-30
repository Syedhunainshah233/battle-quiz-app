#!/usr/bin/env python3
"""Writes the app's website pages (home + privacy/terms/disclaimer) in the style of
syedhunainshah233.github.io into <site_repo>/uc-quiz/.   usage: python3 tools/gen_site.py <site_repo_dir>"""
import html, os, shutil, sys
sys.path.insert(0, os.path.dirname(__file__))
import gen_legal as g

site = sys.argv[1]
out = os.path.join(site, "uc-quiz")
os.makedirs(out, exist_ok=True)
shutil.copy("assets/logo.png", os.path.join(out, "logo.png"))
E_ = html.escape
NAV = ('<nav><a href="./">Home</a><a href="privacy.html">Privacy</a><a href="terms.html">Terms</a>'
       '<a href="disclaimer.html">Disclaimer</a></nav>')

def page(title, sub, body, desc):
    return f"""<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{E_(title)} – {E_(g.APP_NAME)}</title>
<meta name="description" content="{E_(desc)}">
<link rel="stylesheet" href="../style.css">
<link rel="icon" href="logo.png">
</head>
<body>
<header>
  <div class="wrap">
    <div class="bar">
      <a class="name" href="../">SyedTechdevelopers</a>
      {NAV}
    </div>
    <div class="hero">
      <h1>{E_(title)}</h1>
      <p>{E_(sub)}</p>
    </div>
  </div>
</header>
<main class="wrap">
{body}
</main>
<footer>© 2026 SyedTechdevelopers</footer>
</body>
</html>
"""

names = {"privacy-policy": "privacy.html", "terms": "terms.html", "disclaimer": "disclaimer.html"}
for key, (title, secs) in g.DOCS.items():
    body = '<div class="card">' + "".join(
        "<h2>%s</h2><p>%s</p>" % (E_(g.fill(h)), E_(g.fill(b)).replace("\n", "<br>")) for h, b in secs) + "</div>"
    open(os.path.join(out, names[key]), "w", encoding="utf-8").write(
        page(title, f"{g.APP_NAME} · Last updated {g.UPDATED}", body, f"{title} of {g.APP_NAME}"))

home = f"""  <div class="card" style="text-align:center">
    <img src="logo.png" alt="{E_(g.APP_NAME)}" style="width:120px;height:120px;border-radius:26px">
  </div>
  <div class="card">
    <h2>About the game</h2>
    <p>{E_(g.APP_NAME)} is a fun trivia game for Android. Test your knowledge of weapons, ammo, armor, gear and vehicles with random 10-question quizzes and picture questions.</p>
    <ul>
      <li>10 new random questions every quiz</li>
      <li>Picture questions: name the gun, ammo or vehicle</li>
      <li>Finish a quiz to collect 1 UC, or watch an optional ad for 1 UC</li>
      <li>Spend UC in the Shop on rank badges</li>
    </ul>
    <p class="muted">This is only a quiz game. UC are fake game points with no real value. The app is unofficial and not affiliated with any game company. Free to play, shows ads.</p>
  </div>
  <div class="card">
    <h2>Legal</h2>
    <a class="btn" href="privacy.html">Privacy Policy</a>
    <a class="btn" href="terms.html">Terms &amp; Conditions</a>
    <a class="btn" href="disclaimer.html">Disclaimer</a>
  </div>
  <div class="card">
    <h2>Support</h2>
    <p>Questions or bug reports: <a href="mailto:{g.EMAIL}">{g.EMAIL}</a></p>
  </div>"""
open(os.path.join(out, "index.html"), "w", encoding="utf-8").write(
    page(g.APP_NAME, "Picture quizzes about guns, ammo, armor and vehicles.", home,
         f"{g.APP_NAME}: a fun quiz game about guns, ammo, armor and vehicles. Only a quiz game."))
print("site pages written to", out)
