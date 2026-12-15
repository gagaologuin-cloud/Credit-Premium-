# Credit Premium

Flutter app (Android). Package: `com.creditpremium.app`. AdMob production IDs are already set in
`lib/services/ads_service.dart` and `AndroidManifest.xml`. Policy/Terms URLs are set in `lib/config/legal_config.dart`.

## Build the signed .aab (GitHub Actions - easiest)
1. Push this project to a **private** repo (or any repo; `.gitignore` already blocks keystores).
2. Add the 4 secrets listed in `KEYSTORE-INFO.txt` (Settings > Secrets and variables > Actions).
3. Actions tab > "Build signed AAB" > Run workflow. Download `credit-premium-aab` -> `app-release.aab`.
4. Upload the .aab to Play Console (Production or Internal testing).

## Build locally
```
./tools/setup.sh                 # generates android/ scaffold + patches gradle (once)
cp upload-keystore.jks android/app/
# create android/key.properties:
#   storePassword=...  keyPassword=...  keyAlias=upload  storeFile=upload-keystore.jks
flutter pub get
flutter build appbundle --release
```
Use Flutter 3.27.x.

## Legal pages
Upload the `docs/` files (`policy.html`, `terms.html`) to the `Credit-Premium-` GitHub Pages repo.

## Play Console checklist
- Data safety: collects Advertising ID (AdMob); data stays on device otherwise.
- Ads declaration: Yes, contains ads.
- Permissions declarations: exact alarm (reminders) and full-screen intent (alarm screen) - describe as due-date payment reminders/alarms.
- Replace the default Flutter launcher icon before release.
