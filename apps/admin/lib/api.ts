import {
  incidentRows,
  poiRows,
  restrictionRows,
  speedLimitRows,
} from "./mock-data";

const apiBaseUrl =
  process.env.NEXT_PUBLIC_API_BASE_URL ?? "http://localhost:4000/api";

async function fetchWithFallback<T>(
  path: string,
  fallback: T,
): Promise<T> {
  try {
    const response = await fetch(`${apiBaseUrl}${path}`, {
      next: {
        revalidate: 10,
      },
    });

    if (!response.ok) {
      return fallback;
    }

    return (await response.json()) as T;
  } catch {
    return fallback;
  }
}

export const adminApi = {
  incidents: () =>
    fetchWithFallback("/incidents", {
      updatedAt: new Date().toISOString(),
      incidents: incidentRows,
    }),
  restrictions: () =>
    fetchWithFallback("/restrictions", {
      updatedAt: new Date().toISOString(),
      restrictions: restrictionRows,
    }),
  speedLimits: () =>
    fetchWithFallback("/speed-limits/current", {
      currentRoadSegment: speedLimitRows[0],
      updatedAt: new Date().toISOString(),
    }),
  pois: () =>
    fetchWithFallback("/pois", {
      updatedAt: new Date().toISOString(),
      pois: poiRows,
    }),
};

