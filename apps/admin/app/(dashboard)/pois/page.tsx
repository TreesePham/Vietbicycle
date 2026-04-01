import { AppShell } from "../../../components/layout/app-shell";
import { adminApi } from "../../../lib/api";

export default async function PoisPage() {
  const data = await adminApi.pois();

  return (
    <AppShell
      title="Rider POIs"
      description="Manage gas stations, repair shops, parking, and future rider-support places."
    >
      <section
        style={{
          display: "grid",
          gridTemplateColumns: "repeat(auto-fit, minmax(240px, 1fr))",
          gap: "16px",
        }}
      >
        {data.pois.map((poi: any) => (
          <article key={poi.id} className="panel" style={{ padding: "20px", display: "grid", gap: "8px" }}>
            <strong>{poi.name?.en ?? poi.name}</strong>
            <span style={{ color: "var(--primary)", fontWeight: 700 }}>{poi.type}</span>
            <span style={{ color: "var(--muted)" }}>{poi.address ?? poi.district}</span>
          </article>
        ))}
      </section>
    </AppShell>
  );
}
