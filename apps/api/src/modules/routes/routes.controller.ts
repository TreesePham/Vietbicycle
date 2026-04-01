import { Body, Controller, Post } from "@nestjs/common";
import type { ReRouteRequestDto } from "@vietmotor/contracts";
import { PlanRouteDto } from "./dto/plan-route.dto";
import { RoutesService } from "./routes.service";

@Controller("routes")
export class RoutesController {
  constructor(private readonly routesService: RoutesService) {}

  @Post("preview")
  preview(@Body() payload: PlanRouteDto) {
    return this.routesService.previewRoute({
      stops: payload.stops,
      preferences: payload.preferences,
      optimizeStopOrder: payload.optimizeStopOrder,
      alternativeCount: payload.alternativeCount,
    });
  }

  @Post("reroute")
  reroute(@Body() payload: ReRouteRequestDto) {
    return this.routesService.reroute(payload);
  }
}

