export type ProviderId = "tomtom" | "mock";

export type ProviderHealth = {
  provider: ProviderId;
  status: "healthy" | "degraded" | "offline";
  checkedAt: string;
  details?: string;
};

