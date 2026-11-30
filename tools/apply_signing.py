"""CI helper: wires app/android/key.properties into the generated Gradle file."""
import glob, re
f = glob.glob('app/android/app/build.gradle*')[0]
s = open(f).read()
if f.endswith('.kts'):
    block = '''
    val keyProps = Properties().apply { load(FileInputStream(rootProject.file("key.properties"))) }
    signingConfigs {
        create("release") {
            keyAlias = keyProps["keyAlias"] as String
            keyPassword = keyProps["keyPassword"] as String
            storeFile = file(keyProps["storeFile"] as String)
            storePassword = keyProps["storePassword"] as String
        }
    }
    '''
    s = s.replace('buildTypes {', block + 'buildTypes {', 1)
    s = 'import java.io.FileInputStream\nimport java.util.Properties\n\n' + s
    s = re.sub(r'signingConfig\s*=\s*signingConfigs\.getByName\("debug"\)',
               'signingConfig = signingConfigs.getByName("release")', s)
else:
    block = '''
    def keyProps = new Properties()
    keyProps.load(new FileInputStream(rootProject.file("key.properties")))
    signingConfigs {
        release {
            keyAlias keyProps['keyAlias']
            keyPassword keyProps['keyPassword']
            storeFile file(keyProps['storeFile'])
            storePassword keyProps['storePassword']
        }
    }
    '''
    s = s.replace('buildTypes {', block + 'buildTypes {', 1)
    s = s.replace('signingConfig signingConfigs.debug', 'signingConfig signingConfigs.release')
open(f, 'w').write(s)
print(open(f).read())
