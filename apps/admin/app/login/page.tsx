export default function LoginPage() {
  return (
    <main
      className="page-shell"
      style={{
        display: "grid",
        placeItems: "center",
        padding: "32px",
      }}
    >
      <form
        className="panel"
        style={{
          width: "min(420px, 100%)",
          padding: "32px",
          display: "grid",
          gap: "16px",
        }}
      >
        <div style={{ display: "grid", gap: "8px" }}>
          <span className="pill">Admin access</span>
          <h1 style={{ margin: 0 }}>Sign in to manage VietMotor</h1>
          <p style={{ margin: 0, color: "var(--muted)" }}>
            This form is wired for the NestJS admin auth endpoint and can be
            upgraded to NextAuth or a custom auth gateway later.
          </p>
        </div>

        <label style={{ display: "grid", gap: "8px" }}>
          <span>Email</span>
          <input
            type="email"
            placeholder="admin@vietmotor.local"
            style={{
              padding: "14px 16px",
              borderRadius: "14px",
              border: "1px solid var(--border)",
            }}
          />
        </label>

        <label style={{ display: "grid", gap: "8px" }}>
          <span>Password</span>
          <input
            type="password"
            placeholder="vietmotor-admin"
            style={{
              padding: "14px 16px",
              borderRadius: "14px",
              border: "1px solid var(--border)",
            }}
          />
        </label>

        <button
          type="submit"
          style={{
            border: 0,
            borderRadius: "14px",
            padding: "14px 16px",
            background: "var(--primary)",
            color: "white",
            fontWeight: 700,
          }}
        >
          Sign in
        </button>
      </form>
    </main>
  );
}
