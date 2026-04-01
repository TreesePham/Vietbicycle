import {
  IsArray,
  IsBoolean,
  IsIn,
  IsLatitude,
  IsLongitude,
  IsNumber,
  IsString,
  ValidateNested,
} from "class-validator";
import { Type } from "class-transformer";

class StopCoordinatesDto {
  @IsLatitude()
  latitude!: number;

  @IsLongitude()
  longitude!: number;
}

class StopDto {
  @IsString()
  id!: string;

  @IsString()
  label!: string;

  @IsIn(["origin", "destination", "waypoint"])
  kind!: "origin" | "destination" | "waypoint";

  @ValidateNested()
  @Type(() => StopCoordinatesDto)
  coordinates!: StopCoordinatesDto;
}

class RoutePreferencesDto {
  @IsIn(["motorcycle"])
  vehicleProfile!: "motorcycle";

  @IsIn(["fastest"])
  prioritize!: "fastest";

  @IsBoolean()
  avoidHighways!: boolean;

  @IsBoolean()
  avoidMotorcycleRestrictions!: boolean;

  @IsBoolean()
  includeTraffic!: boolean;

  @IsBoolean()
  includeIncidents!: boolean;
}

export class PlanRouteDto {
  @ValidateNested({ each: true })
  @Type(() => StopDto)
  @IsArray()
  stops!: StopDto[];

  @ValidateNested()
  @Type(() => RoutePreferencesDto)
  preferences!: RoutePreferencesDto;

  @IsBoolean()
  optimizeStopOrder!: boolean;

  @IsNumber()
  alternativeCount!: 1 | 2 | 3;
}
