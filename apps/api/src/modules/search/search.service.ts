import { Injectable } from "@nestjs/common";
import type { SearchResponseDto } from "@vietmotor/contracts";
import { TomTomProviderService } from "../provider/tomtom.provider";

@Injectable()
export class SearchService {
  constructor(private readonly provider: TomTomProviderService) {}

  async search(query: string): Promise<SearchResponseDto> {
    return {
      query,
      suggestions: await this.provider.search(query),
    };
  }
}

