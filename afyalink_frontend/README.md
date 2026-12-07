# AfyaLink Flutter app

## Run locally

Install the Flutter dependencies, start the API using the instructions in
`../afyalink_backend/README.md`, then launch the app:

```bash
flutter pub get
flutter run -d linux --dart-define=AFYALINK_API_URL=http://127.0.0.1:8000
```

The Android emulator uses `http://10.0.2.2:8000` by default. For a physical
device, pass a reachable backend address with `--dart-define=AFYALINK_API_URL=...`.
Use HTTPS for deployed API servers.

The SOS flow requests location permission, sends the coordinates to the backend,
and joins the returned LiveKit room. Camera and microphone access are required
for the live call. If location access or the API is unavailable, the app shows
offline emergency instructions.

## Backend setup needed

The API requires PostgreSQL with PostGIS. Live video needs valid LiveKit
credentials in the backend environment. The provider dashboard, home-care
booking, medical folder, and insurance payment screens still use demo data; a
real account system and mobile-money payment gateway are not connected yet.
