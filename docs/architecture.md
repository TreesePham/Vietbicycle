# VietMotor Architecture

## Product direction

VietMotor is an Android-first, motorcycle-first navigation product for Ho Chi Minh City. The first version is guest-first, online-first, and real-time aware, with long-term support for iPhone, nationwide expansion, international growth, and optional user accounts later.

## Monorepo shape

- `apps/mobile`: Flutter rider app with route preview, active navigation, live speed focus, trip history, saved places, and settings.
- `apps/api`: NestJS backend for search, routes, incidents, speed limits, POIs, admin auth, realtime, and notification scaffolding.
- `apps/admin`: Next.js admin panel for operating incidents, restrictions, speed limit data, and rider-support POIs.
- `packages/domain`: shared TypeScript domain vocabulary for backend and admin.
- `packages/contracts`: transport-level contracts and realtime event names for backend and admin.
- `infra`: PostGIS migration and Ho Chi Minh City seed data.

## Realtime model

- Redis is reserved for cache and coordination.
- WebSocket / Socket.IO namespace: `/realtime`
- Event families:
  - `incident.updated`
  - `route.rerouted`
  - `navigation.alert`

## Data strategy

- TomTom is the primary intended provider for route planning, incident feeds, autocomplete, and speed limit enrichment.
- The backend now includes real TomTom HTTP adapters for route preview, search, incidents, POIs, and speed-limit enrichment, while still falling back to mock data when live credentials are not configured.
- Admin-managed overlays are the fallback for restriction and POI management.

## Mobile strategy

- Active navigation keeps the screen awake.
- Live speed is intentionally treated as a primary surface and is currently driven by phone GPS updates with smoothing inside the Flutter state layer.
- Route preview exists before entering active navigation.
- MapLibre powers the current 2D rider map with route, stop, incident, and current-location overlays.
- 3D is deferred.
- Voice guidance is intentionally postponed.

## Scaling path

- Ho Chi Minh City MVP first
- Vietnam-wide geographic coverage next
- iPhone client next via shared Flutter codebase
- Multi-provider routing and account sync later
