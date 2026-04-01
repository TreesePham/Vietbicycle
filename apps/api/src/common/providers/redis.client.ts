import { Injectable, OnModuleDestroy } from "@nestjs/common";
import { ConfigService } from "@nestjs/config";
import Redis from "ioredis";

@Injectable()
export class RedisClient implements OnModuleDestroy {
  readonly raw: Redis;

  constructor(configService: ConfigService) {
    this.raw = new Redis(
      configService.get<string>("REDIS_URL", "redis://localhost:6379"),
      {
        maxRetriesPerRequest: 2
      },
    );
  }

  async onModuleDestroy(): Promise<void> {
    await this.raw.quit();
  }
}

