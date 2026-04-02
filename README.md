# VietMotor

VietMotor is a motorcycle-first, real-time navigation product scaffold focused on Ho Chi Minh City for the first release. This repository is built as a monorepo with a Flutter mobile app, NestJS backend, Next.js admin panel, TypeScript shared packages, and PostGIS-ready infrastructure.

## Stack

- Mobile: Flutter
- Map layer: MapLibre Flutter
- Routing, incidents, autocomplete, speed-limit enrichment: TomTom adapters
- Backend: NestJS
- Database: PostgreSQL + PostGIS
- Cache / realtime coordination: Redis
- Realtime transport: WebSocket / Socket.IO
- Admin: Next.js
- Push notifications: Firebase Cloud Messaging

## Repository layout

```text
apps/
  admin/     Next.js admin console
  api/       NestJS backend
  mobile/    Flutter rider app
packages/
  contracts/ Shared API and realtime contracts
  domain/    Shared TypeScript domain vocabulary
infra/
  database/migrations/
  seeds/
docs/
```

## Product foundations already included

- Android-first motorcycle navigation shell
- Route preview before trip start with 2-3 route alternatives
- Active navigation layout with live GPS-based speed emphasis
- Speed-limit lookup endpoint and overspeed alert hooks
- MapLibre-backed 2D map with route, stop, incident, and rider-location overlays
- TomTom-backed backend adapters for search, route preview, incidents, POIs, and speed-limit enrichment with graceful fallback to local mock data
- Saved places, quick search, trip history, theme and language settings
- Admin panel for incidents, restrictions, speed limits, and rider POIs
- PostGIS migration for geospatial data

## Local setup

### 1. Prerequisites

- Node.js 20+
- pnpm 10+
- Flutter 3.24+
- Android SDK / Android Studio
- Docker Desktop or another Docker runtime

### 2. Infrastructure

```bash
docker compose up -d
```

This starts:

- PostgreSQL + PostGIS on `localhost:5432`
- Redis on `localhost:6379`

### 3. Environment

Copy `.env.example` to `.env` and provide:

- `DATABASE_URL`
- `REDIS_URL`
- `JWT_ADMIN_SECRET`
- `TOMTOM_API_KEY`
- `FCM_SENDER_ID`
- `FCM_ANDROID_API_KEY`

### 4. Install workspace dependencies

```bash
pnpm install
```

### 5. Run the backend

```bash
pnpm --filter @vietmotor/api dev
```

### 6. Run the admin app

```bash
pnpm --filter @vietmotor/admin dev
```

### 7. Run the Flutter app

```bash
cd apps/mobile
flutter pub get
flutter run --dart-define=VIETMOTOR_API_BASE_URL=http://10.0.2.2:4000
```

Notes:

- Use `10.0.2.2` when running on the Android emulator against a backend running on the same machine.
- For a physical Android device, replace the value with your computer's LAN IP.
- You can optionally override the map style with `--dart-define=VIETMOTOR_MAP_STYLE_URL=<style-url>`.
- To render TomTom base tiles in the Flutter app, add `--dart-define=VIETMOTOR_TOMTOM_MAP_API_KEY=<tomtom-map-key>`.
- Map rendering now falls back in this order: custom style URL -> TomTom raster tiles -> built-in OpenStreetMap raster style.

## Important implementation notes

- The backend provider module uses real TomTom HTTP adapters when `TOMTOM_API_KEY` is configured and falls back to local mock data when it is not.
- The mobile app uses MapLibre for a real 2D map surface and Geolocator for live speed and location updates.
- Trip history is local-first by design, but the backend is structured to support future sync.
- Voice guidance is intentionally excluded from the MVP.

## Admin login for the scaffold

Default scaffold values:

- Email: `admin@vietmotor.local`
- Password: `vietmotor-admin`

Override them in `.env`.

## Docs

- [Architecture](docs/architecture.md)
- [Roadmap](docs/roadmap.md)

## Validation status

Validated in this workspace:

- `pnpm build`
- `pnpm --filter @vietmotor/api typecheck`
- `flutter analyze`
- `flutter test`
- `flutter build apk --debug`

Latest debug APK:

- `apps/mobile/build/app/outputs/flutter-apk/app-debug.apk`
