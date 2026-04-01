import { Controller, Get, Query } from "@nestjs/common";
import { SpeedLimitsService } from "./speed-limits.service";

@Controller("speed-limits")
export class SpeedLimitsController {
  constructor(private readonly speedLimitsService: SpeedLimitsService) {}

  @Get("current")
  current(
    @Query("latitude") latitude?: string,
    @Query("longitude") longitude?: string,
    @Query("locale") locale?: "vi" | "en",
  ) {
    const parsedLatitude = latitude ? Number(latitude) : undefined;
    const parsedLongitude = longitude ? Number(longitude) : undefined;

    return this.speedLimitsService.current({
      coordinates:
        parsedLatitude != null && !Number.isNaN(parsedLatitude) &&
        parsedLongitude != null && !Number.isNaN(parsedLongitude)
          ? {
              latitude: parsedLatitude,
              longitude: parsedLongitude,
            }
          : undefined,
      locale: locale === "en" ? "en" : "vi",
    });
  }
}
