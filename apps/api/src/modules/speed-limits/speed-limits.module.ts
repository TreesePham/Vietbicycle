import { Module } from "@nestjs/common";
import { ProviderModule } from "../provider/provider.module";
import { SpeedLimitsController } from "./speed-limits.controller";
import { SpeedLimitsService } from "./speed-limits.service";

@Module({
  imports: [ProviderModule],
  controllers: [SpeedLimitsController],
  providers: [SpeedLimitsService],
})
export class SpeedLimitsModule {}
