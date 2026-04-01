import { Module } from "@nestjs/common";
import { ConfigModule, ConfigService } from "@nestjs/config";
import { TypeOrmModule } from "@nestjs/typeorm";
import {
  buildTypeOrmOptions,
  getAppConfig,
} from "./common/config/app.config";
import { envValidationSchema } from "./common/config/validation";
import { RedisClient } from "./common/providers/redis.client";
import { HealthController } from "./modules/health/health.controller";
import { AdminAuthModule } from "./modules/admin-auth/admin-auth.module";
import { IncidentsModule } from "./modules/incidents/incidents.module";
import { NotificationsModule } from "./modules/notifications/notifications.module";
import { PoisModule } from "./modules/pois/pois.module";
import { ProviderModule } from "./modules/provider/provider.module";
import { RealtimeModule } from "./modules/realtime/realtime.module";
import { RestrictionsModule } from "./modules/restrictions/restrictions.module";
import { RoutesModule } from "./modules/routes/routes.module";
import { SearchModule } from "./modules/search/search.module";
import { SettingsModule } from "./modules/settings/settings.module";
import { SpeedLimitsModule } from "./modules/speed-limits/speed-limits.module";
import { TripsModule } from "./modules/trips/trips.module";

@Module({
  imports: [
    ConfigModule.forRoot({
      isGlobal: true,
      validationSchema: envValidationSchema,
    }),
    TypeOrmModule.forRootAsync({
      inject: [ConfigService],
      useFactory: (configService: ConfigService) =>
        buildTypeOrmOptions(getAppConfig(configService)),
    }),
    ProviderModule,
    SearchModule,
    RoutesModule,
    IncidentsModule,
    RestrictionsModule,
    SpeedLimitsModule,
    PoisModule,
    TripsModule,
    NotificationsModule,
    RealtimeModule,
    AdminAuthModule,
    SettingsModule,
  ],
  controllers: [HealthController],
  providers: [RedisClient],
})
export class AppModule {}
