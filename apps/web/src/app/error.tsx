"use client";

import { useEffect } from "react";
import { reportClientError } from "./_components/client-error-reporter";

export default function ErrorPage({ reset }: { error: Error; reset: () => void }) {
  useEffect(() => {
    reportClientError("render");
  }, []);

  return (
    <main>
      <h1>問題が発生しました</h1>
      <p>時間をおいて再度お試しください。解決しない場合はサポート窓口までご連絡ください。</p>
      <button type="button" onClick={reset}>
        再読み込み
      </button>
    </main>
  );
}
