"""CI helper: turn off R8/minify for release (it strips androidx.work and crashes at startup)."""
import glob, re
f = glob.glob('app/android/app/build.gradle*')[0]
s = open(f).read()
if f.endswith('.kts'):
    ins = '            isMinifyEnabled = false\n            isShrinkResources = false\n'
else:
    ins = '            minifyEnabled false\n            shrinkResources false\n'
s, n = re.subn(r'(\brelease\s*\{\n)(?!\s*(isMinifyEnabled|minifyEnabled))', lambda m: m.group(1) + ins, s, count=0)
open(f, 'w').write(s)
print(open(f).read())
