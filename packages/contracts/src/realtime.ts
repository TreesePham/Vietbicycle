import type { RoadIncident } from "@vietmotor/domain";

export type RealtimeEventName =
  | "incident.created"
  | "incident.updated"
  | "route.rerouted"
  | "navigation.alert";

export type NavigationAlertEvent = {
  event: "navigation.alert";
  title: string;
  body: string;
  severity: "info" | "warning" | "critical";
};

export type RouteReroutedEvent = {
  event: "route.rerouted";
  routeId: string;
  recommendedRouteId: string;
  reason: "traffic_jam" | "accident" | "construction";
};

export type IncidentUpdatedEvent = {
  event: "incident.updated";
  incident: RoadIncident;
};

