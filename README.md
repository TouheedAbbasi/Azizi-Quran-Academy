[README.md](https://github.com/user-attachments/files/36561695/README.md)
# Azizi Quran Academy App — Phase 4

Phase 4 adds the Quran and study-material library to the existing Phase 2 project. It keeps the current Supabase authentication, role checks, branding, and GitHub Actions APK workflow.

## Included

- Separate in-app reader for Quran Para PDFs, Madani Qaida PDFs, and course books.
- 30 Para catalogue entries and three Madani Qaida placeholders.
- Admin can add/edit/publish/unpublish/remove material metadata from the app.
- Student and teacher accounts can read only published material.
- PDFs are stored in a **private** Supabase Storage bucket and loaded into the in-app PDF viewer. There is no download/share button in the app UI.
- Existing Phase 2 management screens and workflows are preserved.

## Upgrade the existing GitHub repository

1. Back up your current repository, then replace its files with this ZIP's `aqa/` contents. Keep the same GitHub repository.
2. Supabase Dashboard → SQL Editor: run `supabase/phase4_schema.sql`. This migration assumes Phase 1 and Phase 2 migrations are already installed.
3. Supabase Storage will have a private bucket named `aqa-study-materials`.
4. Upload the client's **original, unchanged** PDFs to these paths:
   - `quran/para-01.pdf` through `quran/para-30.pdf`
   - `qaida/madani-qaida-1.pdf` through `qaida/madani-qaida-3.pdf`
5. In the app, sign in as Admin → Quran & Study Material → select 30 Paras or Qaida → edit each entry and switch **Published for students** on after confirming the file path. Course PDFs can be added from the Courses tab with their Storage paths.
6. Confirm GitHub Actions secrets `SUPABASE_URL` and `SUPABASE_ANON_KEY` still exist, then run Actions → Build APK.

## Course catalogue

Add course PDFs under the Courses tab. Use category `course_material` automatically selected when that tab is active. Example Storage paths: `courses/tajweed-book-1.pdf`, `courses/forty-hadith.pdf`, `courses/masnoon-duain.pdf`.

## Important security and limitations

- Do not put the Supabase `service_role` key in the Flutter app or GitHub secrets used by this client build. The app uses the anon key and database/storage RLS policies.
- No in-app download button is provided. However, any PDF displayed on a device must be transmitted to that device; a determined user may still extract or capture content. This is not DRM and cannot guarantee screenshot/copy prevention.
- The supplied Quran and Qaida PDFs were not present in the available project files when this phase was prepared. They are **not** bundled in this ZIP and must be uploaded unchanged to the private bucket.
- This is source-level work. Build and test through GitHub Actions and on a real Android device before distributing. No successful APK build or device test is claimed here.

## Phase 5 (sign-up approval, certificates, notifications, reports)
1. Supabase SQL Editor: run `supabase/phase5_schema.sql` (after schema, phase2, phase4).
2. Authentication -> Sign In / Providers -> **Allow new users to sign up: ON**, and **Confirm email: OFF** (admin approval is the gate).
3. New accounts (app sign-up or created in dashboard) start as *pending students*. Admin approves them in the app: Approvals.
4. Admin: Certificates -> Issue. Students linked to a login see their own certificates.

## Phase 3 (enrollment, attendance, fees)
1. Run `supabase/phase3_schema.sql` (after phase5).
2. Admin -> Enrollment: (a) link each student record to its login, (b) set each batch's teacher login, (c) tick students into batches.
3. Teacher/Admin -> Attendance: pick batch + date, mark P/A/L/Lv, Save. Student sees own attendance %.
4. Admin -> Fees: add fee per student per month, update amount paid. Student sees own fees.

## Public home + free Quran (Phase 6 UI)
- App opens on a public Home (no login). Quran Majeed (30 paras) is bundled in `assets/quran/` and readable offline by everyone.
- Login/Register are reached from Home / Account tab. Logged-in users also get a "Quran Majeed" tile.
- Edit course text in `lib/course_data.dart`.

## Phase 6 (public pages in 3 languages, applications)
- Run `supabase/phase6_schema.sql` (after phase5). Public Apply form saves to `applications`; admin sees them in Applications.
- Languages: English, Hinglish, Urdu (switch on Home / menu button). All text lives in `lib/l10n.dart`, courses in `lib/course_data.dart`.
- Contact details in `lib/academy_info.dart`. Admin/teacher/student management screens are still English.

## Phase 7 (live classes via Google Meet)
- Run `supabase/phase7_schema.sql` (after phase3).
- Admin/teacher: Live Classes -> Schedule: pick batch, paste the Meet link, date/time. Students of that batch see it and tap "Join class".
- Free Google accounts: group Meet calls stop after 60 minutes.

## Phase 8 (UPI fee payments)
- Run `supabase/phase8_schema.sql` (after phase3). UPI ID is set in `lib/academy_info.dart` (kUpiId / kUpiName).
- Student: Fees -> tap an unpaid fee -> scan QR / pay with UPI app -> enter UTR. Admin: Fees -> check icon -> Approve (adds amount to the fee).

## Phase 9 (fees, batches, founder profile, dashboard redesign)
- Run `supabase/phase9_schema.sql` (after phase6). Then make the founder an admin with the update statement inside it.
- Founder photo: `assets/teachers/abdul_rab.jpg`. Course fees: `lib/course_data.dart` (kAdmissionFee at the bottom). Time slots: `slot.1..5` in `lib/l10n.dart`.

## Phase 10 (open student sign-up)
- Run `supabase/phase10_schema.sql` (after phase5). Anyone can register and log in as a Student immediately.
- Teacher/Admin login is a small "Staff login" link in More. To make a teacher: they register as a student, then Admin -> Users -> tap the user -> Make Teacher. Admins are created only with SQL.

## Phase 11 (books, fixed signing key, backup, fee generation, delete account)
- SQL: paste `supabase/RUN_ALL_REMAINING.sql` once in SQL Editor (it contains phases 5,3,7,6,8,9,10,11).
- Books: upload the 4 PDFs into bucket aqa-study-materials, folder `books/` (then Study Material -> Add and type the path).
- GitHub secrets for a fixed signing key: KEYSTORE_BASE64, KEYSTORE_PASSWORD, KEY_ALIAS, KEY_PASSWORD (see AQA_SIGNING_SECRETS_PRIVATE.txt).
- Backup: add secret SUPABASE_DB_URL (Session pooler connection string), then run "Database backup" in Actions. It also runs daily.
- Admin -> Courses & Batches: set a monthly fee per batch; Fees -> magic wand creates this month's fee records.

## Phase 12 (push notifications)
- Firebase project: azizi-quran-academy. `firebase/google-services.json` is committed (public app config only).
- Supabase: run `supabase/phase12_schema.sql`; deploy Edge Function `send-push` (supabase/functions/send-push/index.ts) with "Verify JWT" OFF; add secret FIREBASE_SERVICE_ACCOUNT (service-account JSON).
- Admin -> Notifications -> New: saves the message and sends a push to the chosen audience.

## Phase 13 (payments clarity, books visible, dashboards, motion)
- Run `supabase/phase13_schema.sql` (after phase6 and phase11). Guests see book titles; reading needs a free student login.
- Admission form (admission tab) now asks for the Rs 100 admission fee with a UPI QR; the UTR is saved on the application; admin marks it received.

## Phase 14-16 (fix + polish)
- Fixed the theme build error. Added Android SDK safety net (tools/patch_android_sdk.py) and password tools:
  everyone: menu (three dots) -> Change my password; admin: Users -> tap a user -> Set a new password (run supabase/phase14_schema.sql).
- `supabase/RUN_ALL_REMAINING.sql` now contains phases 5,3,7,6,8,9,10,11,12,13,14 and is safe to run again.

## Phase 15 (admin redesign, big PDFs, admin account)
- New shared UI kit `lib/ui_kit.dart` (cards, pills, filters, search, empty/error states). Restyled: Users, Applications, Fees, Reports, Notifications, Study Material, Students/Teachers/Courses/Batches.
- Books of any size up to 50 MB open (downloaded in pieces, with a progress bar). Admin: Study Material -> Add book -> Choose PDF from phone.
- SQL: phase15 raises the bucket limit to 50 MB (inside RUN_ALL_REMAINING.sql).
