import type { TypeOrmModuleOptions } from "@nestjs/typeorm";
import type { ConfigService } from "@nestjs/config";
import {
  IncidentEntity,
  PoiEntity,
  RestrictionEntity,
  SpeedLimitEntity,
  TripHistoryEntity,
} from "../../database/entities";

export type AppConfig = {
  appName: string;
  port: number;
  baseUrl: string;
  databaseUrl: string;
  redisUrl: string;
  tomTomApiKey?: string;
  tomTomBaseUrl: string;
  adminJwtSecret: string;
  adminEmail: string;
  adminPassword: string;
};

export const getAppConfig = (configService: ConfigService): AppConfig => ({
  appName: configService.get<string>("APP_NAME", "VietMotor"),
  port: Number(configService.get<string>("API_PORT", "4000")),
  baseUrl: configService.get<string>("API_BASE_URL", "http://localhost:4000"),
  databaseUrl: configService.get<string>(
    "DATABASE_URL",
    "postgres://vietmotor:vietmotor@localhost:5432/vietmotor",
  ),
  redisUrl: configService.get<string>("REDIS_URL", "redis://localhost:6379"),
  tomTomApiKey: configService.get<string>("TOMTOM_API_KEY"),
  tomTomBaseUrl: configService.get<string>(
    "TOMTOM_BASE_URL",
    "https://api.tomtom.com",
  ),
  adminJwtSecret: configService.get<string>(
    "JWT_ADMIN_SECRET",
    "replace-me",
  ),
  adminEmail: configService.get<string>("ADMIN_EMAIL", "admin@vietmotor.local"),
  adminPassword: configService.get<string>(
    "ADMIN_PASSWORD",
    "vietmotor-admin",
  ),
});

export const buildTypeOrmOptions = (
  appConfig: AppConfig,
): TypeOrmModuleOptions => ({
  type: "postgres",
  url: appConfig.databaseUrl,
  entities: [
    IncidentEntity,
    RestrictionEntity,
    SpeedLimitEntity,
    PoiEntity,
    TripHistoryEntity,
  ],
  synchronize: false,
});
