import { Injectable, Logger } from "@nestjs/common";
import { ConfigService } from "@nestjs/config";
import type {
  Coordinates,
  PointOfInterest,
  ProviderHealth,
  RoadIncident,
  RouteAlternative,
  RoutePlanRequest,
  RoutePlanResponse,
  RouteStop,
} from "@vietmotor/domain";
import type { SearchSuggestionDto } from "@vietmotor/contracts";

const hcmcCenter: Coordinates = { latitude: 10.7769, longitude: 106.7009 };
const hcmcNorthEast: Coordinates = { latitude: 10.8709, longitude: 106.8071 };
const hcmcSouthWest: Coordinates = { latitude: 10.6849, longitude: 106.5871 };

type ProviderLocale = "vi" | "en";

type IncidentQuery = {
  center?: Coordinates;
  radiusMeters?: number;
  locale?: ProviderLocale;
};

type PoiQuery = {
  center?: Coordinates;
  locale?: ProviderLocale;
};

type SpeedLimitQuery = {
  coordinates?: Coordinates;
  locale?: ProviderLocale;
};

type TomTomSearchResponse = {
  results?: Array<{
    id?: string;
    poi?: { name?: string };
    address?: { freeformAddress?: string };
    position?: { lat?: number; lon?: number };
  }>;
};

type TomTomRouteResponse = {
  routes?: Array<{
    summary?: {
      lengthInMeters?: number;
      travelTimeInSeconds?: number;
      trafficDelayInSeconds?: number;
    };
    guidance?: {
      instructions?: Array<{
        message?: string;
      }>;
    };
    legs?: Array<{
      points?: Array<{
        latitude?: number;
        longitude?: number;
      }>;
    }>;
    sections?: Array<{
      sectionType?: string;
      startPointIndex?: number;
      endPointIndex?: number;
      magnitudeOfDelay?: number;
      simpleCategory?: string;
      speedLimitInKmh?: number;
    }>;
    optimizedWaypoints?: Array<{
      providedIndex?: number;
      optimizedIndex?: number;
    }>;
  }>;
};

type TomTomIncidentResponse = {
  incidents?: Array<{
    id?: string;
    type?: string;
    geometry?: {
      type?: string;
      coordinates?: unknown;
    };
    properties?: {
      iconCategory?: number;
      magnitudeOfDelay?: number;
      startTime?: string;
      endTime?: string;
      from?: string;
      to?: string;
      roadNumbers?: string[];
      events?: Array<{
        description?: string;
      }>;
    };
  }>;
};

type TomTomReverseGeocodeResponse = {
  addresses?: Array<{
    address?: {
      streetName?: string;
      municipality?: string;
      speedLimit?: number;
    };
    position?: {
      lat?: number;
      lon?: number;
    };
  }>;
};

@Injectable()
export class TomTomProviderService {
  private readonly logger = new Logger(TomTomProviderService.name);
  private readonly apiKey?: string;
  private readonly baseUrl: string;

  constructor(private readonly configService: ConfigService) {
    this.apiKey = this.configService.get<string>("TOMTOM_API_KEY");
    this.baseUrl = this.configService.get<string>(
      "TOMTOM_BASE_URL",
      "https://api.tomtom.com",
    );
  }

  getHealth(): ProviderHealth {
    return {
      provider: this.apiKey ? "tomtom" : "mock",
      status: this.apiKey ? "healthy" : "degraded",
      details: this.apiKey
        ? "TomTom provider configured."
        : "TOMTOM_API_KEY missing, mock routing/search/incidents enabled.",
      checkedAt: new Date().toISOString(),
    };
  }

  async search(query: string): Promise<SearchSuggestionDto[]> {
    if (!this.apiKey) {
      return this.getMockSuggestions(query);
    }

    const trimmed = query.trim();
    if (!trimmed) {
      return this.getMockSuggestions(query);
    }

    try {
      const params = new URLSearchParams({
        key: this.apiKey,
        lat: String(hcmcCenter.latitude),
        lon: String(hcmcCenter.longitude),
        radius: "25000",
        limit: "6",
        language: "vi-VN",
      });

      const payload = await this.fetchJson<TomTomSearchResponse>(
        `/search/2/search/${encodeURIComponent(trimmed)}.json?${params.toString()}`,
      );

      const suggestions: SearchSuggestionDto[] = (payload.results ?? []).flatMap(
        (result, index) => {
          const latitude = result.position?.lat;
          const longitude = result.position?.lon;

          if (latitude == null || longitude == null) {
            return [];
          }

          return [
            {
            id: result.id ?? `tomtom-search-${index}`,
            title: result.poi?.name ?? trimmed,
            subtitle:
              result.address?.freeformAddress ?? "Ho Chi Minh City, Vietnam",
            coordinates: {
              latitude,
              longitude,
            },
            category: result.poi?.name ? "poi" : "address",
            },
          ];
        },
      );

      return suggestions.length > 0 ? suggestions : this.getMockSuggestions(query);
    } catch (error) {
      this.logger.warn(
        `TomTom search failed, using mock suggestions: ${this.describeError(error)}`,
      );
      return this.getMockSuggestions(query);
    }
  }

  async planRoute(input: RoutePlanRequest): Promise<RoutePlanResponse> {
    if (!this.apiKey || input.stops.length < 2) {
      return this.getMockRoutePlan(input);
    }

    try {
      const waypointPath = this.buildWaypointPath(input.stops);
      const params = new URLSearchParams({
        key: this.apiKey,
        travelMode: "motorcycle",
        traffic: String(input.preferences.includeTraffic),
        routeRepresentation: "polyline",
        instructionsType: "text",
        computeBestOrder: String(input.optimizeStopOrder),
        language: "vi-VN",
      });

      params.append("sectionType", "traffic");
      params.append("sectionType", "speedLimit");
      params.append("sectionType", "travelMode");

      if (input.preferences.avoidHighways) {
        params.append("avoid", "motorways");
      }

      if (input.alternativeCount > 1) {
        params.set("maxAlternatives", String(input.alternativeCount - 1));
      }

      const payload = await this.fetchJson<TomTomRouteResponse>(
        `/routing/1/calculateRoute/${waypointPath}/json?${params.toString()}`,
      );

      const routes = (payload.routes ?? [])
        .map((route, index) => this.mapTomTomRoute(route, input, index))
        .filter((route): route is RouteAlternative => route != null);

      if (routes.length == 0) {
        return this.getMockRoutePlan(input);
      }

      const optimizedStops = this.resolveOptimizedStops(
        input.stops,
        payload.routes?.[0]?.optimizedWaypoints,
      );

      return {
        primaryRouteId: routes[0]?.id ?? "route-1",
        routes,
        optimizedStops,
        recalculatedAt: new Date().toISOString(),
      };
    } catch (error) {
      this.logger.warn(
        `TomTom route calculation failed, using mock routes: ${this.describeError(error)}`,
      );
      return this.getMockRoutePlan(input);
    }
  }

  async getIncidents(query: IncidentQuery = {}): Promise<RoadIncident[]> {
    if (!this.apiKey) {
      return this.getMockIncidents();
    }

    try {
      const bbox = this.getIncidentBoundingBox(query.center, query.radiusMeters);
      const params = new URLSearchParams({
        key: this.apiKey,
        bbox,
        language: query.locale === "en" ? "en-US" : "vi-VN",
        timeValidityFilter: "present",
      });

      params.set(
        "fields",
        "{incidents{type,geometry{type,coordinates},properties{iconCategory,magnitudeOfDelay,startTime,endTime,from,to,roadNumbers,events{description}}}}",
      );

      const payload = await this.fetchJson<TomTomIncidentResponse>(
        `/traffic/services/5/incidentDetails?${params.toString()}`,
      );

      const incidents = (payload.incidents ?? [])
        .map((incident, index) => this.mapTomTomIncident(incident, index))
        .filter((incident): incident is RoadIncident => incident != null);

      return incidents.length > 0 ? incidents : this.getMockIncidents();
    } catch (error) {
      this.logger.warn(
        `TomTom incidents failed, using mock incidents: ${this.describeError(error)}`,
      );
      return this.getMockIncidents();
    }
  }

  async getPois(query: PoiQuery = {}): Promise<PointOfInterest[]> {
    if (!this.apiKey) {
      return this.getMockPois();
    }

    const locale = query.locale === "en" ? "en-US" : "vi-VN";
    const center = query.center ?? hcmcCenter;

    try {
      const [gasStations, parking, repairShops] = await Promise.all([
        this.searchPois("gas station", center, locale, "gas_station", 2),
        this.searchPois("parking", center, locale, "parking", 2),
        this.searchPois("motorbike repair", center, locale, "repair_shop", 2),
      ]);

      const pois = [...gasStations, ...parking, ...repairShops];
      return pois.length > 0 ? pois : this.getMockPois();
    } catch (error) {
      this.logger.warn(
        `TomTom POI lookup failed, using mock POIs: ${this.describeError(error)}`,
      );
      return this.getMockPois();
    }
  }

  async getSpeedLimit(query: SpeedLimitQuery = {}) {
    if (!this.apiKey || !query.coordinates) {
      return {
        speedLimitKph: 50,
        source: this.apiKey ? "mock" : "mock",
      };
    }

    const locale = query.locale === "en" ? "en-US" : "vi-VN";

    try {
      const params = new URLSearchParams({
        key: this.apiKey,
        returnSpeedLimit: "true",
        radius: "40",
        language: locale,
      });

      const payload = await this.fetchJson<TomTomReverseGeocodeResponse>(
        `/search/2/reverseGeocode/${query.coordinates.latitude},${query.coordinates.longitude}.json?${params.toString()}`,
      );

      const speedLimit = payload.addresses?.[0]?.address?.speedLimit;

      return {
        speedLimitKph:
          typeof speedLimit === "number" && speedLimit > 0 ? speedLimit : 50,
        source:
          typeof speedLimit === "number" && speedLimit > 0 ? "tomtom" : "mock",
      };
    } catch (error) {
      this.logger.warn(
        `TomTom reverse geocode speed limit failed, using fallback: ${this.describeError(error)}`,
      );
      return {
        speedLimitKph: 50,
        source: "mock",
      };
    }
  }

  private async searchPois(
    searchTerm: string,
    center: Coordinates,
    language: string,
    type: PointOfInterest["type"],
    limit: number,
  ): Promise<PointOfInterest[]> {
    const params = new URLSearchParams({
      key: this.apiKey ?? "",
      lat: String(center.latitude),
      lon: String(center.longitude),
      radius: "12000",
      limit: String(limit),
      language,
    });

    const payload = await this.fetchJson<TomTomSearchResponse>(
      `/search/2/search/${encodeURIComponent(searchTerm)}.json?${params.toString()}`,
    );

    return (payload.results ?? []).flatMap((result, index) => {
        const latitude = result.position?.lat;
        const longitude = result.position?.lon;
        if (latitude == null || longitude == null) {
          return [];
        }

        const baseName =
          result.poi?.name ?? `${this.getPoiNamePrefix(type)} ${index + 1}`;

        const poi: PointOfInterest = {
          id: `${type}-${result.id ?? index}`,
          type,
          name: {
            vi: baseName,
            en: baseName,
          },
          coordinates: { latitude, longitude },
          address: result.address?.freeformAddress ?? "Ho Chi Minh City",
          managedByAdmin: false,
        };

        return [poi];
      });
  }

  private mapTomTomRoute(
    route: NonNullable<TomTomRouteResponse["routes"]>[number],
    input: RoutePlanRequest,
    index: number,
  ): RouteAlternative | null {
    const points = this.extractRoutePoints(route);
    if (points.length < 2) {
      return null;
    }

    const trafficDelay = route.summary?.trafficDelayInSeconds ?? 0;
    const warnings = this.extractRouteWarnings(route, points, input.preferences);

    return {
      id: `route-${index + 1}`,
      label:
        index == 0
          ? "Fastest"
          : trafficDelay > 0
            ? `Alternative +${Math.round(trafficDelay / 60)} min`
            : `Alternative ${index + 1}`,
      durationSeconds: route.summary?.travelTimeInSeconds ?? 0,
      distanceMeters: route.summary?.lengthInMeters ?? 0,
      tollsIncluded: false,
      usesRestrictedRoads: warnings.some(
        (warning) => warning.kind === "motorcycle_restriction",
      ),
      avoidsMotorcycleRestrictedRoads:
        input.preferences.avoidMotorcycleRestrictions,
      geometry: {
        polyline: this.encodeSimplePolyline(points),
        points,
      },
      warnings,
    };
  }

  private extractRouteWarnings(
    route: NonNullable<TomTomRouteResponse["routes"]>[number],
    points: Coordinates[],
    preferences: RoutePlanRequest["preferences"],
  ): RoadIncident[] {
    return (route.sections ?? [])
      .map<RoadIncident | null>((section, index) => {
        if (!section.sectionType) {
          return null;
        }

        const pointIndex = Math.min(
          section.startPointIndex ?? 0,
          points.length - 1,
        );
        const coordinates = points[Math.max(pointIndex, 0)] ?? hcmcCenter;

        if (
          section.sectionType === "traffic" &&
          (section.magnitudeOfDelay ?? 0) > 120
        ) {
          const warning: RoadIncident = {
            id: `route-traffic-${index}`,
            kind: "traffic_jam",
            severity:
              (section.magnitudeOfDelay ?? 0) > 480 ? "high" : "medium",
            title: {
              vi: "Un tac giao thong tren lo trinh",
              en: "Traffic congestion on route",
            },
            description: {
              vi: "He thong da danh dau doan duong dang cham.",
              en: "The provider marked this route segment as congested.",
            },
            coordinates,
            activeFrom: new Date().toISOString(),
            source: "tomtom",
            impact: {
              blocked: false,
              delayMinutes: Math.max(
                1,
                Math.round((section.magnitudeOfDelay ?? 0) / 60),
              ),
              rerouteRecommended: preferences.includeTraffic,
            },
          };

          return warning;
        }

        if (
          section.sectionType === "travelMode" &&
          preferences.avoidMotorcycleRestrictions
        ) {
          const warning: RoadIncident = {
            id: `route-restriction-${index}`,
            kind: "motorcycle_restriction",
            severity: "medium",
            title: {
              vi: "Can kiem tra doan duong han che xe may",
              en: "Check motorcycle restriction segment",
            },
            description: {
              vi: "He thong giu doan duong nay trong danh sach can theo doi.",
              en: "This segment is flagged for motorcycle suitability review.",
            },
            coordinates,
            activeFrom: new Date().toISOString(),
            source: "tomtom",
            impact: {
              blocked: false,
              delayMinutes: 0,
              rerouteRecommended: false,
            },
          };

          return warning;
        }

        return null;
      })
      .filter((incident): incident is RoadIncident => incident != null);
  }

  private extractRoutePoints(
    route: NonNullable<TomTomRouteResponse["routes"]>[number],
  ): Coordinates[] {
    return (route.legs ?? [])
      .flatMap((leg) => leg.points ?? [])
      .map((point) => ({
        latitude: point.latitude ?? hcmcCenter.latitude,
        longitude: point.longitude ?? hcmcCenter.longitude,
      }));
  }

  private resolveOptimizedStops(
    stops: RouteStop[],
    optimizedWaypoints:
      | NonNullable<TomTomRouteResponse["routes"]>[number]["optimizedWaypoints"]
      | undefined,
  ): RouteStop[] {
    if (!optimizedWaypoints || optimizedWaypoints.length == 0 || stops.length < 3) {
      return stops;
    }

    const origin = stops[0];
    const destination = stops[stops.length - 1];
    const waypoints = stops.slice(1, -1);
    const reorderedWaypoints = [...waypoints];

    for (const item of optimizedWaypoints) {
      const providedIndex = item.providedIndex ?? -1;
      const optimizedIndex = item.optimizedIndex ?? -1;
      if (
        providedIndex < 0 ||
        optimizedIndex < 0 ||
        providedIndex >= waypoints.length ||
        optimizedIndex >= waypoints.length
      ) {
        return stops;
      }

      reorderedWaypoints[optimizedIndex] = waypoints[providedIndex];
    }

    return [origin, ...reorderedWaypoints, destination];
  }

  private mapTomTomIncident(
    incident: NonNullable<TomTomIncidentResponse["incidents"]>[number],
    index: number,
  ): RoadIncident | null {
    const coordinates = this.extractIncidentCoordinates(incident.geometry?.coordinates);
    if (!coordinates) {
      return null;
    }

    const iconCategory = incident.properties?.iconCategory ?? 0;
    const delayMinutes = Math.max(
      0,
      Math.round((incident.properties?.magnitudeOfDelay ?? 0) / 60),
    );
    const description =
      incident.properties?.events?.map((item) => item.description).find(Boolean) ??
      incident.properties?.from ??
      incident.properties?.to ??
      "Traffic incident";

    return {
      id: incident.id ?? `tomtom-incident-${index}`,
      kind: this.mapIconCategoryToIncidentKind(iconCategory),
      severity: this.mapDelayToSeverity(delayMinutes),
      title: {
        vi: this.buildIncidentTitle(iconCategory, "vi"),
        en: this.buildIncidentTitle(iconCategory, "en"),
      },
      description: {
        vi: description,
        en: description,
      },
      coordinates,
      activeFrom: incident.properties?.startTime ?? new Date().toISOString(),
      activeUntil: incident.properties?.endTime,
      source: "tomtom",
      impact: {
        blocked: iconCategory == 8,
        delayMinutes,
        rerouteRecommended: delayMinutes >= 3 || iconCategory == 8,
      },
    };
  }

  private extractIncidentCoordinates(rawCoordinates: unknown): Coordinates | null {
    if (Array.isArray(rawCoordinates) && rawCoordinates.length >= 2) {
      if (
        typeof rawCoordinates[0] === "number" &&
        typeof rawCoordinates[1] === "number"
      ) {
        return {
          latitude: rawCoordinates[1],
          longitude: rawCoordinates[0],
        };
      }

      const nested = rawCoordinates[0];
      if (Array.isArray(nested)) {
        return this.extractIncidentCoordinates(nested);
      }
    }

    return null;
  }

  private mapIconCategoryToIncidentKind(
    iconCategory: number,
  ): RoadIncident["kind"] {
    switch (iconCategory) {
      case 1:
      case 2:
        return "accident";
      case 6:
      case 7:
      case 8:
      case 9:
        return "traffic_jam";
      case 10:
      case 11:
        return "construction";
      default:
        return "traffic_jam";
    }
  }

  private buildIncidentTitle(
    iconCategory: number,
    locale: ProviderLocale,
  ): string {
    const kind = this.mapIconCategoryToIncidentKind(iconCategory);
    if (locale === "vi") {
      switch (kind) {
        case "accident":
          return "Su co tai nan";
        case "construction":
          return "Cong trinh tren duong";
        default:
          return "Ket xe tren tuyen";
      }
    }

    switch (kind) {
      case "accident":
        return "Accident reported";
      case "construction":
        return "Road work reported";
      default:
        return "Congestion on route";
    }
  }

  private mapDelayToSeverity(
    delayMinutes: number,
  ): RoadIncident["severity"] {
    if (delayMinutes >= 15) {
      return "critical";
    }
    if (delayMinutes >= 8) {
      return "high";
    }
    if (delayMinutes >= 3) {
      return "medium";
    }
    return "low";
  }

  private buildWaypointPath(stops: RouteStop[]): string {
    return stops
      .map((stop) => `${stop.coordinates.latitude},${stop.coordinates.longitude}`)
      .join(":");
  }

  private getIncidentBoundingBox(
    center = hcmcCenter,
    radiusMeters = 7500,
  ): string {
    const latitudeDelta = radiusMeters / 111_320;
    const longitudeDelta =
      radiusMeters /
      (111_320 * Math.cos((center.latitude * Math.PI) / 180));

    const southWest = {
      latitude: Math.max(hcmcSouthWest.latitude, center.latitude - latitudeDelta),
      longitude: Math.max(
        hcmcSouthWest.longitude,
        center.longitude - longitudeDelta,
      ),
    };
    const northEast = {
      latitude: Math.min(hcmcNorthEast.latitude, center.latitude + latitudeDelta),
      longitude: Math.min(
        hcmcNorthEast.longitude,
        center.longitude + longitudeDelta,
      ),
    };

    return [
      southWest.longitude,
      southWest.latitude,
      northEast.longitude,
      northEast.latitude,
    ].join(",");
  }

  private encodeSimplePolyline(points: Coordinates[]): string {
    return points.map((point) => `${point.latitude},${point.longitude}`).join(";");
  }

  private async fetchJson<T>(path: string): Promise<T> {
    const response = await fetch(`${this.baseUrl}${path}`, {
      headers: {
        Accept: "application/json",
      },
      signal: AbortSignal.timeout(10_000),
    });

    if (!response.ok) {
      const body = await response.text();
      throw new Error(`HTTP ${response.status}: ${body}`);
    }

    return (await response.json()) as T;
  }

  private describeError(error: unknown): string {
    if (error instanceof Error) {
      return error.message;
    }

    return String(error);
  }

  private getPoiNamePrefix(type: PointOfInterest["type"]): string {
    switch (type) {
      case "gas_station":
        return "Gas station";
      case "parking":
        return "Parking";
      case "repair_shop":
        return "Motorbike repair";
      case "home":
        return "Home";
      case "work":
        return "Work";
      case "favorite":
        return "Favorite";
    }
  }

  private getMockSuggestions(query: string): SearchSuggestionDto[] {
    return [
      {
        id: "mock-ben-thanh",
        title: "Ben Thanh Market",
        subtitle: "District 1, Ho Chi Minh City",
        coordinates: { latitude: 10.7724, longitude: 106.6981 },
        category: "landmark",
      },
      {
        id: "mock-post-office",
        title: "Saigon Central Post Office",
        subtitle: "District 1, Ho Chi Minh City",
        coordinates: { latitude: 10.7798, longitude: 106.6991 },
        category: "landmark",
      },
      {
        id: "mock-thao-dien",
        title: "Thao Dien",
        subtitle: "Thu Duc, Ho Chi Minh City",
        coordinates: { latitude: 10.8011, longitude: 106.7318 },
        category: "district",
      },
    ].filter((item) =>
      `${item.title} ${item.subtitle}`.toLowerCase().includes(query.toLowerCase()),
    );
  }

  private getMockRoutePlan(input: RoutePlanRequest): RoutePlanResponse {
    const routes: RouteAlternative[] = Array.from({
      length: input.alternativeCount,
    }).map((_, index) => ({
      id: `route-${index + 1}`,
      label: index === 0 ? "Fastest" : `Alternative ${index + 1}`,
      durationSeconds: 1400 + index * 180,
      distanceMeters: 8200 + index * 400,
      tollsIncluded: false,
      usesRestrictedRoads: false,
      avoidsMotorcycleRestrictedRoads: true,
      geometry: {
        polyline: this.encodeSimplePolyline(
          input.stops.map((stop) => stop.coordinates),
        ),
        points: input.stops.map((stop) => stop.coordinates),
      },
      warnings: [],
    }));

    return {
      primaryRouteId: routes[0]?.id ?? "route-1",
      routes,
      optimizedStops: input.optimizeStopOrder
        ? [...input.stops].sort((a, b) => a.label.localeCompare(b.label))
        : input.stops,
      recalculatedAt: new Date().toISOString(),
    };
  }

  private getMockIncidents(): RoadIncident[] {
    return [
      {
        id: "incident-traffic-jam",
        kind: "traffic_jam",
        severity: "high",
        title: {
          vi: "Ket xe o Quan 1",
          en: "Traffic jam in District 1",
        },
        description: {
          vi: "Luu luong xe cao, nen doi tuyen.",
          en: "Heavy congestion, reroute recommended.",
        },
        coordinates: { latitude: 10.7755, longitude: 106.7019 },
        activeFrom: new Date().toISOString(),
        source: this.apiKey ? "tomtom" : "mock",
        impact: {
          blocked: false,
          delayMinutes: 9,
          rerouteRecommended: true,
        },
      },
      {
        id: "incident-flooding",
        kind: "flooding",
        severity: "medium",
        title: {
          vi: "Ngap cuc bo o Binh Thanh",
          en: "Localized flooding in Binh Thanh",
        },
        description: {
          vi: "Xe may nen tranh doan nay.",
          en: "Motorcycles should avoid this segment.",
        },
        coordinates: { latitude: 10.8034, longitude: 106.7137 },
        activeFrom: new Date().toISOString(),
        source: "mock",
        impact: {
          blocked: false,
          delayMinutes: 6,
          rerouteRecommended: true,
        },
      },
    ];
  }

  private getMockPois(): PointOfInterest[] {
    return [
      {
        id: "poi-gas-1",
        type: "gas_station",
        name: {
          vi: "Cay xang Nguyen Thi Minh Khai",
          en: "Nguyen Thi Minh Khai Gas Station",
        },
        coordinates: { latitude: 10.7818, longitude: 106.6918 },
        address: "Nguyen Thi Minh Khai, District 3",
        managedByAdmin: true,
      },
      {
        id: "poi-repair-1",
        type: "repair_shop",
        name: {
          vi: "Tiem sua xe Tran Hung Dao",
          en: "Tran Hung Dao Repair Shop",
        },
        coordinates: { latitude: 10.7588, longitude: 106.6803 },
        address: "Tran Hung Dao, District 5",
        managedByAdmin: true,
      },
      {
        id: "poi-parking-1",
        type: "parking",
        name: {
          vi: "Bai giu xe Le Loi",
          en: "Le Loi Parking",
        },
        coordinates: { latitude: 10.7732, longitude: 106.7003 },
        address: "Le Loi, District 1",
        managedByAdmin: true,
      },
    ];
  }
}
