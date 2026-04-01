import { AppShell } from "../../../components/layout/app-shell";
import { adminApi } from "../../../lib/api";

export default async function SpeedLimitsPage() {
  const data = await adminApi.speedLimits();

  return (
    <AppShell
      title="Speed Limits"
      description="Audit and override speed-limit metadata for motorcycle-aware navigation."
    >
      <section className="panel" style={{ padding: "22px", display: "grid", gap: "12px" }}>
        <strong>{data.currentRoadSegment.corridor ?? "Current sample segment"}</strong>
        <span style={{ color: "var(--muted)" }}>
          {data.currentRoadSegment.speedLimitKph} km/h · source {data.currentRoadSegment.source}
        </span>
      </section>
    </AppShell>
  );
}

