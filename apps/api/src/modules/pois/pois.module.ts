import { Module } from "@nestjs/common";
import { ProviderModule } from "../provider/provider.module";
import { PoisController } from "./pois.controller";
import { PoisService } from "./pois.service";

@Module({
  imports: [ProviderModule],
  controllers: [PoisController],
  providers: [PoisService],
})
export class PoisModule {}

