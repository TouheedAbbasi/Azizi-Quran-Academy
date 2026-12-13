"""Writes the Firebase values as Android resources (same thing the google-services plugin does),
so Firebase starts automatically, even when the app is closed. No Gradle plugin needed."""
import json, os, sys
src = 'firebase/google-services.json'
if not os.path.exists(src):
    print('no google-services.json: push disabled'); sys.exit(0)
d = json.load(open(src))
c = d['client'][0]
vals = {
    'google_app_id': c['client_info']['mobilesdk_app_id'],
    'gcm_defaultSenderId': d['project_info']['project_number'],
    'google_api_key': c['api_key'][0]['current_key'],
    'google_storage_bucket': d['project_info'].get('storage_bucket', ''),
    'project_id': d['project_info']['project_id'],
}
os.makedirs('android/app/src/main/res/values', exist_ok=True)
xml = '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n' + ''.join(
    '    <string name="%s" translatable="false">%s</string>\n' % (k, v) for k, v in vals.items()) + '</resources>\n'
open('android/app/src/main/res/values/aqa_firebase_values.xml', 'w').write(xml)
print('Firebase resources written for', vals['project_id'])
