import { Module } from "@nestjs/common";
import { ProviderModule } from "../provider/provider.module";
import { SearchController } from "./search.controller";
import { SearchService } from "./search.service";

@Module({
  imports: [ProviderModule],
  controllers: [SearchController],
  providers: [SearchService],
})
export class SearchModule {}

