import type { Route } from "next";
import Link from "next/link";

const links = [
  { href: "/dashboard", label: "Overview" },
  { href: "/incidents", label: "Incidents" },
  { href: "/restrictions", label: "Restrictions" },
  { href: "/speed-limits", label: "Speed Limits" },
  { href: "/pois", label: "Rider POIs" },
] as const;

export function AppShell({
  title,
  description,
  children,
}: {
  title: string;
  description: string;
  children: React.ReactNode;
}) {
  return (
    <div
      className="page-shell"
      style={{
        display: "grid",
        gridTemplateColumns: "260px minmax(0, 1fr)",
        minHeight: "100vh",
      }}
    >
      <aside
        style={{
          borderRight: "1px solid var(--border)",
          padding: "24px 20px",
          display: "grid",
          gap: "20px",
          background: "rgba(255,255,255,0.72)",
          backdropFilter: "blur(18px)",
        }}
      >
        <div style={{ display: "grid", gap: "10px" }}>
          <span className="pill">VietMotor</span>
          <div>
            <h2 style={{ margin: 0 }}>Admin console</h2>
            <p style={{ margin: "8px 0 0", color: "var(--muted)" }}>
              Ho Chi Minh City rider operations
            </p>
          </div>
        </div>

        <nav style={{ display: "grid", gap: "10px" }}>
          {links.map((link) => (
            <Link
              key={link.href}
              href={link.href as Route}
              style={{
                padding: "12px 14px",
                borderRadius: "14px",
                border: "1px solid var(--border)",
                background: "rgba(255,255,255,0.7)",
                fontWeight: 600,
              }}
            >
              {link.label}
            </Link>
          ))}
        </nav>
      </aside>

      <main style={{ padding: "28px" }}>
        <div style={{ display: "grid", gap: "20px" }}>
          <header
            className="panel"
            style={{ padding: "28px", display: "grid", gap: "10px" }}
          >
            <span className="pill">{title}</span>
            <h1 style={{ margin: 0, fontSize: "32px" }}>{title}</h1>
            <p style={{ margin: 0, color: "var(--muted)" }}>{description}</p>
          </header>
          {children}
        </div>
      </main>
    </div>
  );
}
