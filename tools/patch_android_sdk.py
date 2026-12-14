"""Safety net: if an Android plugin was built against an older compileSdk than its dependencies need,
raise it to 36. Does nothing (and never breaks the build) when it cannot."""
import os
p = 'android/build.gradle.kts'
if not os.path.exists(p):
    print('root build.gradle.kts not found - skipped'); raise SystemExit(0)
s = open(p).read()
if 'aqaCompileSdkNet' in s:
    raise SystemExit(0)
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
open(p, 'w').write(s)
print('compileSdk safety net added')
