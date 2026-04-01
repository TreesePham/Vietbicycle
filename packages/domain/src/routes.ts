import type { Coordinates, RouteGeometry } from "./geo";
import type { RoadIncident } from "./incidents";

export type VehicleProfile = "motorcycle";

export type RouteStop = {
  id: string;
  label: string;
  coordinates: Coordinates;
  kind: "origin" | "destination" | "waypoint";
  lockedOrder?: boolean;
};

export type RouteAlternative = {
  id: string;
  label: string;
  durationSeconds: number;
  distanceMeters: number;
  tollsIncluded: boolean;
  usesRestrictedRoads: boolean;
  avoidsMotorcycleRestrictedRoads: boolean;
  geometry: RouteGeometry;
  warnings: RoadIncident[];
};

export type NavigationPreferences = {
  vehicleProfile: VehicleProfile;
  prioritize: "fastest";
  avoidHighways: boolean;
  avoidMotorcycleRestrictions: boolean;
  includeTraffic: boolean;
  includeIncidents: boolean;
};

export type RoutePlanRequest = {
  stops: RouteStop[];
  preferences: NavigationPreferences;
  optimizeStopOrder: boolean;
  alternativeCount: 3 | 2 | 1;
};

export type RoutePlanResponse = {
  primaryRouteId: string;
  routes: RouteAlternative[];
  optimizedStops: RouteStop[];
  recalculatedAt: string;
};

