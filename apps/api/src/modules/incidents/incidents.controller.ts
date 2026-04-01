import {
  Controller,
  Get,
  NotFoundException,
  Param,
  Query,
} from "@nestjs/common";
import { IncidentsService } from "./incidents.service";

@Controller("incidents")
export class IncidentsController {
  constructor(private readonly incidentsService: IncidentsService) {}

  @Get()
  list(
    @Query("latitude") latitude?: string,
    @Query("longitude") longitude?: string,
    @Query("radiusMeters") radiusMeters?: string,
    @Query("locale") locale?: "vi" | "en",
  ) {
    const parsedLatitude = latitude ? Number(latitude) : undefined;
    const parsedLongitude = longitude ? Number(longitude) : undefined;
    const parsedRadius = radiusMeters ? Number(radiusMeters) : undefined;

    return this.incidentsService.getActiveIncidents({
      center:
        parsedLatitude != null && !Number.isNaN(parsedLatitude) &&
        parsedLongitude != null && !Number.isNaN(parsedLongitude)
          ? {
              latitude: parsedLatitude,
              longitude: parsedLongitude,
            }
          : undefined,
      radiusMeters:
        parsedRadius != null && !Number.isNaN(parsedRadius)
          ? parsedRadius
          : undefined,
      locale: locale === "en" ? "en" : "vi",
    });
  }

  @Get(":id")
  async detail(@Param("id") id: string) {
    const incident = await this.incidentsService.getIncidentById(id);

    if (!incident) {
      throw new NotFoundException("Incident not found.");
    }

    return incident;
  }
}
