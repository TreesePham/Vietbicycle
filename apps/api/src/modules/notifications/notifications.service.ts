import { Injectable, Logger } from "@nestjs/common";

@Injectable()
export class NotificationsService {
  private readonly logger = new Logger(NotificationsService.name);

  async notifyRouteIncident(title: string, body: string) {
    this.logger.log(`FCM placeholder: ${title} - ${body}`);

    return {
      delivered: false,
      reason: "FCM provider credentials are not configured in local scaffold.",
    };
  }

  async notifyOverspeed(speedKph: number, speedLimitKph: number) {
    return this.notifyRouteIncident(
      "Overspeed alert",
      `Current speed ${speedKph} km/h exceeds ${speedLimitKph} km/h.`,
    );
  }
}

