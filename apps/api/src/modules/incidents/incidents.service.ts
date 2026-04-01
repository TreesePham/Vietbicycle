import { Injectable } from "@nestjs/common";
import type { IncidentFeedDto } from "@vietmotor/contracts";
import type { Coordinates } from "@vietmotor/domain";
import type { RoadIncident } from "@vietmotor/domain";
import { TomTomProviderService } from "../provider/tomtom.provider";

@Injectable()
export class IncidentsService {
  constructor(private readonly provider: TomTomProviderService) {}

  async getActiveIncidents(query?: {
    center?: Coordinates;
    radiusMeters?: number;
    locale?: "vi" | "en";
  }): Promise<IncidentFeedDto> {
    return {
      updatedAt: new Date().toISOString(),
      incidents: await this.provider.getIncidents(query),
    };
  }

  async getIncidentById(id: string): Promise<RoadIncident | undefined> {
    const incidents = await this.provider.getIncidents();
    return incidents.find((incident) => incident.id === id);
  }
}
