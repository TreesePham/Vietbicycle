import { Module } from "@nestjs/common";
import { TomTomProviderService } from "./tomtom.provider";

@Module({
  providers: [TomTomProviderService],
  exports: [TomTomProviderService],
})
export class ProviderModule {}

