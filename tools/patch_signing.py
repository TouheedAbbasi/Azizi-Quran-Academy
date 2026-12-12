"""Makes the release APK use our fixed keystore (android/key.properties). Safe: does nothing if it cannot match."""
import os, sys

kts = 'android/app/build.gradle.kts'
if not os.path.exists(kts):
    print('build.gradle.kts not found - keeping the debug key'); sys.exit(0)
s = open(kts).read()
if 'keystoreProperties' in s:
    sys.exit(0)
if 'signingConfig = signingConfigs.getByName("debug")' not in s or '    buildTypes {' not in s or 'android {' not in s:
    print('Unexpected build file layout - keeping the debug key'); sys.exit(0)
s = 'import java.util.Properties\nimport java.io.FileInputStream\n\n' + s
s = s.replace('android {', '''val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {''', 1)
s = s.replace('    buildTypes {', '''    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String
            keyPassword = keystoreProperties["keyPassword"] as String
            storeFile = file(keystoreProperties["storeFile"] as String)
            storePassword = keystoreProperties["storePassword"] as String
        }
    }
    buildTypes {''', 1)
s = s.replace('signingConfig = signingConfigs.getByName("debug")', 'signingConfig = signingConfigs.getByName("release")')
open(kts, 'w').write(s)
print('Release signing enabled')
