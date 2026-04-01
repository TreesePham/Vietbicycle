import { AppShell } from "../../../components/layout/app-shell";
import { adminApi } from "../../../lib/api";

export default async function RestrictionsPage() {
  const data = await adminApi.restrictions();

  return (
    <AppShell
      title="Restrictions"
      description="Manage motorcycle-restricted corridors and policy overlays."
    >
      <section className="panel" style={{ padding: "22px", display: "grid", gap: "14px" }}>
        {data.restrictions.map((row: any) => (
          <article
            key={row.id}
            style={{
              padding: "16px",
              borderRadius: "18px",
              border: "1px solid var(--border)",
              background: "var(--surface-strong)",
            }}
          >
            <strong>{row.title?.en ?? row.title}</strong>
            <p style={{ margin: "8px 0 0", color: "var(--muted)" }}>
              {row.type} · {row.status ?? (row.active ? "active" : "inactive")}
            </p>
          </article>
        ))}
      </section>
    </AppShell>
  );
}

