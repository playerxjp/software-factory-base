"use client";

import { useEffect } from "react";

// window の error と unhandledrejection を報告 API へ送る（bootstrap 8）。
// 送るのは画面名・種別・SHA だけ。URL のクエリ、入力値、例外メッセージは送らない。
export function reportClientError(kind: "render" | "error" | "unhandledrejection") {
  const screen = window.location.pathname.split("/")[1] || "home";
  void fetch("/api/client-errors", {
    method: "POST",
    headers: { "content-type": "application/json" },
    body: JSON.stringify({ screen, kind, sha: process.env.NEXT_PUBLIC_VERCEL_GIT_COMMIT_SHA }),
    keepalive: true,
  }).catch(() => {});
}

export function ClientErrorReporter() {
  useEffect(() => {
    const onError = () => reportClientError("error");
    const onRejection = () => reportClientError("unhandledrejection");
    window.addEventListener("error", onError);
    window.addEventListener("unhandledrejection", onRejection);
    return () => {
      window.removeEventListener("error", onError);
      window.removeEventListener("unhandledrejection", onRejection);
    };
  }, []);
  return null;
}
