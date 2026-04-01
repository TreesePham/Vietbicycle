import { Injectable } from "@nestjs/common";
import type { PlanRouteResponseDto, ReRouteRequestDto } from "@vietmotor/contracts";
import { TomTomProviderService } from "../provider/tomtom.provider";

@Injectable()
export class RoutesService {
  constructor(private readonly provider: TomTomProviderService) {}

  async previewRoute(payload: {
    stops: PlanRouteResponseDto["optimizedStops"];
    preferences: ReRouteRequestDto["preferences"];
    optimizeStopOrder: boolean;
    alternativeCount: 1 | 2 | 3;
  }): Promise<PlanRouteResponseDto> {
    const response = await this.provider.planRoute({
      stops: payload.stops,
      preferences: payload.preferences,
      optimizeStopOrder: payload.optimizeStopOrder,
      alternativeCount: payload.alternativeCount,
    });

    return {
      primaryRouteId: response.primaryRouteId,
      optimizedStops: response.optimizedStops,
      routes: response.routes,
      previewOnly: true,
    };
  }

  async reroute(payload: ReRouteRequestDto): Promise<PlanRouteResponseDto> {
    const response = await this.provider.planRoute({
      stops: payload.remainingStops,
      preferences: payload.preferences,
      optimizeStopOrder: false,
      alternativeCount: 3,
    });

    return {
      primaryRouteId: response.primaryRouteId,
      optimizedStops: response.optimizedStops,
      routes: response.routes,
      previewOnly: false,
    };
  }
}

