import type { Coordinates, LocalizedLabel } from "./geo";

export type IncidentSeverity = "low" | "medium" | "high" | "critical";

export type IncidentKind =
  | "traffic_jam"
  | "accident"
  | "flooding"
  | "construction"
  | "motorcycle_restriction"
  | "highway_restriction";

export type TravelImpact = {
  delayMinutes?: number;
  blocked: boolean;
  rerouteRecommended: boolean;
};

export type RoadIncident = {
  id: string;
  kind: IncidentKind;
  severity: IncidentSeverity;
  title: LocalizedLabel;
  description: LocalizedLabel;
  coordinates: Coordinates;
  activeFrom: string;
  activeUntil?: string;
  source: "tomtom" | "admin" | "mock";
  impact: TravelImpact;
};

