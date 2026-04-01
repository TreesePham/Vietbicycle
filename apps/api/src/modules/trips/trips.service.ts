import { Injectable } from "@nestjs/common";
import type { TripHistoryRecord } from "@vietmotor/domain";

@Injectable()
export class TripsService {
  private readonly mockTrips: TripHistoryRecord[] = [
    {
      id: "trip-001",
      originLabel: "Home",
      originCoordinates: { latitude: 10.7792, longitude: 106.6995 },
      destinationLabel: "Ben Thanh Market",
      destinationCoordinates: { latitude: 10.7724, longitude: 106.6981 },
      durationSeconds: 1320,
      averageSpeedKph: 27.4,
      distanceMeters: 6100,
      startedAt: new Date(Date.now() - 1000 * 60 * 28).toISOString(),
      completedAt: new Date().toISOString(),
    },
  ];

  list() {
    return {
      syncReady: true,
      storageMode: "local-first",
      trips: this.mockTrips,
    };
  }
}

