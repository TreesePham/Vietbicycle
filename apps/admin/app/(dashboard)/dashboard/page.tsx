import { AppShell } from "../../../components/layout/app-shell";
import { StatCard } from "../../../components/ui/stat-card";
import { adminApi } from "../../../lib/api";

export default async function DashboardPage() {
  const [incidents, pois] = await Promise.all([
    adminApi.incidents(),
    adminApi.pois(),
  ]);

  return (
    <AppShell
      title="Overview"
      description="Operational snapshot for the Ho Chi Minh City motorcycle navigation MVP."
    >
      <section
        style={{
          display: "grid",
          gridTemplateColumns: "repeat(auto-fit, minmax(220px, 1fr))",
          gap: "16px",
        }}
      >
        <StatCard label="Active incidents" value={`${incidents.incidents.length}`} />
        <StatCard label="Managed rider POIs" value={`${pois.pois.length}`} accent="var(--accent)" />
        <StatCard label="Realtime status" value="Ready" accent="var(--primary)" />
      </section>
    </AppShell>
  );
}

