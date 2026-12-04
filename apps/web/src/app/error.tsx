"use client";

import { useEffect } from "react";

export default function ErrorPage({ reset }: { error: Error; reset: () => void }) {
  useEffect(() => {
    // 生の例外メッセージは送らない（bootstrap 8）
    void fetch("/api/client-errors", {
      method: "POST",
      headers: { "content-type": "application/json" },
      body: JSON.stringify({ screen: window.location.pathname.split("/")[1] || "home", kind: "render" }),
    });
  }, []);

  return (
    <main>
      <h1>問題が発生しました</h1>
      <button type="button" onClick={reset}>
        再読み込み
      </button>
    </main>
  );
}
