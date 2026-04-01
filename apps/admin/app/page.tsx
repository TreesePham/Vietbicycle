import Link from "next/link";

export default function HomePage() {
  return (
    <main
      className="page-shell"
      style={{
        display: "grid",
        placeItems: "center",
        padding: "32px",
      }}
    >
      <section
        className="panel"
        style={{
          width: "min(760px, 100%)",
          padding: "40px",
          display: "grid",
          gap: "20px",
        }}
      >
        <span className="pill">VietMotor Admin</span>
        <div style={{ display: "grid", gap: "12px" }}>
          <h1 style={{ margin: 0, fontSize: "40px" }}>
            Operations dashboard for incidents, speed limits, and rider POIs.
          </h1>
          <p style={{ margin: 0, color: "var(--muted)", lineHeight: 1.6 }}>
            This admin surface manages the Ho Chi Minh City MVP data layer while
            the mobile product remains guest-first for riders.
          </p>
        </div>
        <div style={{ display: "flex", gap: "12px", flexWrap: "wrap" }}>
          <Link
            href="/dashboard"
            style={{
              padding: "14px 20px",
              borderRadius: "16px",
              background: "var(--primary)",
              color: "white",
              fontWeight: 700,
            }}
          >
            Open dashboard
          </Link>
          <Link
            href="/login"
            style={{
              padding: "14px 20px",
              borderRadius: "16px",
              border: "1px solid var(--border)",
              fontWeight: 700,
            }}
          >
            Admin login
          </Link>
        </div>
      </section>
    </main>
  );
}

