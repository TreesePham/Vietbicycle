import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "VietMotor Admin",
  description: "Operations dashboard for motorcycle-first navigation data.",
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  );
}

