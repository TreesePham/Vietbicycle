import type { Coordinates } from "./geo";

export type SavedPlace = {
  id: string;
  type: "home" | "work" | "favorite";
  label: string;
  coordinates: Coordinates;
  address: string;
};

export type TripHistoryRecord = {
  id: string;
  originLabel: string;
  originCoordinates: Coordinates;
  destinationLabel: string;
  destinationCoordinates: Coordinates;
  durationSeconds: number;
  averageSpeedKph: number;
  distanceMeters: number;
  startedAt: string;
  completedAt?: string;
};

