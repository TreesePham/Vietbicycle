import type { Coordinates } from "@vietmotor/domain";
import { Injectable } from "@nestjs/common";
import { TomTomProviderService } from "../provider/tomtom.provider";

@Injectable()
export class SpeedLimitsService {
  constructor(private readonly provider: TomTomProviderService) {}

  async current(query?: {
    coordinates?: Coordinates;
    locale?: "vi" | "en";
  }) {
    const response = await this.provider.getSpeedLimit(query);

    return {
      currentRoadSegment: response,
      updatedAt: new Date().toISOString(),
    };
  }
}
