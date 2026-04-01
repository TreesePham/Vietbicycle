export function StatCard({
  label,
  value,
  accent,
}: {
  label: string;
  value: string;
  accent?: string;
}) {
  return (
    <article
      className="panel"
      style={{
        padding: "22px",
        display: "grid",
        gap: "8px",
      }}
    >
      <span style={{ color: "var(--muted)", fontSize: "14px" }}>{label}</span>
      <strong style={{ fontSize: "32px", color: accent ?? "var(--foreground)" }}>
        {value}
      </strong>
    </article>
  );
}

