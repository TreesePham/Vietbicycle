import type {
  NavigationPreferences,
  RouteAlternative,
  RoutePlanRequest,
  RouteStop,
} from "@vietmotor/domain";

export type PlanRouteRequestDto = RoutePlanRequest & {
  riderLocale: "vi" | "en";
};

export type PlanRouteResponseDto = {
  primaryRouteId: string;
  optimizedStops: RouteStop[];
  routes: RouteAlternative[];
  previewOnly: boolean;
};

export type ReRouteRequestDto = {
  activeRouteId: string;
  currentStopId: string;
  remainingStops: RouteStop[];
  currentLocation: {
    latitude: number;
    longitude: number;
  };
  preferences: NavigationPreferences;
};

