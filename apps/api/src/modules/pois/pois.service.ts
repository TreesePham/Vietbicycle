import { Injectable } from "@nestjs/common";
import { TomTomProviderService } from "../provider/tomtom.provider";

@Injectable()
export class PoisService {
  constructor(private readonly provider: TomTomProviderService) {}

  async list() {
    return {
      updatedAt: new Date().toISOString(),
      pois: await this.provider.getPois(),
    };
  }
}

