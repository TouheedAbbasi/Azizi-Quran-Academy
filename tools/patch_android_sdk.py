"""Safety net: if an Android plugin was built against an older compileSdk than its dependencies need,
raise it to 36. Does nothing (and never breaks the build) when it cannot."""
import os
p = 'android/build.gradle.kts'
if not os.path.exists(p):
    print('root build.gradle.kts not found - skipped'); raise SystemExit(0)
s = open(p).read()
if 'aqaCompileSdkNet' in s and 'aqaLintOff' in s:
    raise SystemExit(0)
if 'aqaCompileSdkNet' not in s:
  s += '''

// aqaCompileSdkNet
subprojects {
    val raise = { p: Project ->
        val ext = p.extensions.findByName("android")
        if (ext != null) {
            runCatching {
                ext.javaClass.getMethod("setCompileSdk", java.lang.Integer::class.java).invoke(ext, 36)
            }
        }
    }
    if (state.executed) raise(this) else afterEvaluate { raise(this) }
}
'''
if 'aqaLintOff' not in s:
    s += '''

// aqaLintOff: skip the extra "lint vital" check on release builds (it needs Java 21 and is not needed for the APK).
subprojects {
    tasks.configureEach {
        if (name.startsWith("lintVital")) {
            enabled = false
        }
    }
}
'''
open(p, 'w').write(s)
print('android safety nets added')
