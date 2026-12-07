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

The SOS flow requests location permission, sends coordinates to the backend,
and joins the returned LiveKit room. Camera and microphone access are required
for the live call. If location access is denied, the app offers emergency
instructions; if the API or LiveKit connection fails, the call screen offers
offline instructions. AfyaLink does not place a phone call or dispatch an
ambulance automatically.

## Backend setup needed

The map, facility locations, provider listings, health folder records, and
insurance balances are sample data. Home-care booking and insurance payment
are interface previews only. The API requires PostgreSQL with PostGIS. Live
video needs valid LiveKit credentials in the backend environment. A real
account system and mobile-money payment gateway are not connected yet.
