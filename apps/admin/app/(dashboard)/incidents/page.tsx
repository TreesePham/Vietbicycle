import { AppShell } from "../../../components/layout/app-shell";
import { adminApi } from "../../../lib/api";

export default async function IncidentsPage() {
  const data = await adminApi.incidents();

  return (
    <AppShell
      title="Incidents"
      description="Manage jams, accidents, flooding, blocked roads, and motorcycle restrictions."
    >
      <section className="panel" style={{ padding: "22px" }}>
        <table style={{ width: "100%", borderCollapse: "collapse" }}>
          <thead>
            <tr style={{ textAlign: "left", color: "var(--muted)" }}>
              <th>ID</th>
              <th>Kind</th>
              <th>District</th>
              <th>Severity</th>
              <th>Source</th>
            </tr>
          </thead>
          <tbody>
            {data.incidents.map((incident: any) => (
              <tr key={incident.id} style={{ borderTop: "1px solid var(--border)" }}>
                <td style={{ padding: "12px 0" }}>{incident.id}</td>
                <td>{incident.kind}</td>
                <td>{incident.district ?? incident.title?.en ?? "HCMC"}</td>
                <td>{incident.severity}</td>
                <td>{incident.source}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </section>
    </AppShell>
  );
}

