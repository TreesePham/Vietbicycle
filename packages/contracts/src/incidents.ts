import type { IncidentKind, RoadIncident } from "@vietmotor/domain";

export type IncidentFeedDto = {
  updatedAt: string;
  incidents: RoadIncident[];
};

export type IncidentFilterDto = {
  kinds?: IncidentKind[];
  routeId?: string;
};

