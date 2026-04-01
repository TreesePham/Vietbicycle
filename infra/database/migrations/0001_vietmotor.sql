CREATE EXTENSION IF NOT EXISTS postgis;
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

CREATE TABLE IF NOT EXISTS incidents (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  kind TEXT NOT NULL,
  severity TEXT NOT NULL,
  title JSONB NOT NULL,
  description JSONB NOT NULL,
  location geometry(Point, 4326) NOT NULL,
  source TEXT NOT NULL DEFAULT 'admin',
  impact JSONB NOT NULL,
  active_from TIMESTAMPTZ NOT NULL,
  active_until TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS road_restrictions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  type TEXT NOT NULL,
  title JSONB NOT NULL,
  geometry geometry(MultiLineString, 4326) NOT NULL,
  active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS speed_limits (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  geometry geometry(MultiLineString, 4326) NOT NULL,
  speed_limit_kph INTEGER NOT NULL,
  source TEXT NOT NULL DEFAULT 'provider',
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS pois (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  type TEXT NOT NULL,
  name JSONB NOT NULL,
  address TEXT NOT NULL,
  location geometry(Point, 4326) NOT NULL,
  managed_by_admin BOOLEAN NOT NULL DEFAULT TRUE,
  opening_hours TEXT,
  phone_number TEXT,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS trip_history (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  origin_label TEXT NOT NULL,
  origin_location geometry(Point, 4326) NOT NULL,
  destination_label TEXT NOT NULL,
  destination_location geometry(Point, 4326) NOT NULL,
  duration_seconds INTEGER NOT NULL,
  average_speed_kph DOUBLE PRECISION NOT NULL,
  distance_meters DOUBLE PRECISION NOT NULL,
  started_at TIMESTAMPTZ NOT NULL,
  completed_at TIMESTAMPTZ
);

CREATE INDEX IF NOT EXISTS incidents_location_gix ON incidents USING GIST(location);
CREATE INDEX IF NOT EXISTS road_restrictions_geometry_gix ON road_restrictions USING GIST(geometry);
CREATE INDEX IF NOT EXISTS speed_limits_geometry_gix ON speed_limits USING GIST(geometry);
CREATE INDEX IF NOT EXISTS pois_location_gix ON pois USING GIST(location);

