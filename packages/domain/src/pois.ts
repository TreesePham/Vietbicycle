import type { Coordinates, LocalizedLabel } from "./geo";

export type PointOfInterestType =
  | "home"
  | "work"
  | "favorite"
  | "gas_station"
  | "repair_shop"
  | "parking";

export type PointOfInterest = {
  id: string;
  type: PointOfInterestType;
  name: LocalizedLabel;
  coordinates: Coordinates;
  address: string;
  openingHours?: string;
  phoneNumber?: string;
  managedByAdmin: boolean;
};

