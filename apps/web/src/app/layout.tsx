import type { Metadata } from "next";
import type { ReactNode } from "react";
import { ClientErrorReporter } from "./_components/client-error-reporter";

export const metadata: Metadata = {
  title: "Software Factory",
};

export default function RootLayout({ children }: { children: ReactNode }) {
  return (
    <html lang="ja">
      <body style={{ fontFamily: "system-ui, sans-serif", margin: "2rem" }}>
        <ClientErrorReporter />
        {children}
      </body>
    </html>
  );
}
