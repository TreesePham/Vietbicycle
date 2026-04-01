export type Coordinates = {
  latitude: number;
  longitude: number;
};

export type BoundingBox = {
  northEast: Coordinates;
  southWest: Coordinates;
};

export type LocalizedLabel = {
  vi: string;
  en: string;
};

export type RouteGeometry = {
  polyline: string;
  points: Coordinates[];
};

export type TimestampedLocation = {
  coordinates: Coordinates;
  speedKph?: number;
  heading?: number;
  recordedAt: string;
};

