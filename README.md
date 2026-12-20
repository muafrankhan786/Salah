# Salah Connect (Flutter prototype)

Setup: `flutter create . --org com.salahconnect --project-name salah_connect` (generates android/ios), keep lib/ and pubspec.yaml, add assets/chime.mp3, then `flutter pub get && flutter run`.

## Done in this scaffold
- Emerald/white/gold theme, Prayer Mode toggle + banner, five prayers, countdown
- Prayer times from lat/lng + IANA zone (adhan + timezone pkg; DST handled by tz database)
- GPS detection + device IANA zone, calculation method, Hanafi/Shafi Asr, 12/24h, world clock line
- Language switch without restart, saved in prefs, RTL for ar/ur/fa; en/hi/ur/ar strings

## Still to build (next steps)
1. Cities DB: import GeoNames (CC-BY, includes IANA zone per city) into SQLite; search UI, flags, favourites.
2. Remaining 13 languages: reviewed by native speakers (no machine translation); Islamic calendar strings.
3. Chime + prayer notifications: flutter_local_notifications zonedSchedule, exact alarms, assets/chime.mp3.
4. Home widget: home_widget package + Android AppWidgetProvider (next prayer, time, countdown via Chronometer).
5. Incoming call notification: callers' calls cannot be seen by other users' apps from the phone alone. Use a backend + FCM (high priority push) triggered when your phone's telephony state becomes RINGING (READ_PHONE_STATE, READ_CALL_LOG for number/name, with explicit consent). No call recording.
6. Voice announcement (record + audioplayers), profile page, persist remaining settings.

Not compiled or run here (no Flutter SDK/network in this sandbox): expect small API fixes on first build.
