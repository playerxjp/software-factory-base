// サーバー側の構造化ログ（bootstrap 8）。Vercel Runtime Logs で operation・outcome・requestId で絞り込む。
// URL・トークン・入力値・個人情報を渡さない。

export type LogFields = {
  operation: string;
  outcome: string;
  requestId?: string;
  [key: string]: string | number | boolean | undefined;
};

const releaseSha = process.env.VERCEL_GIT_COMMIT_SHA ?? "local";

function write(level: "info" | "error", fields: LogFields) {
  const line = JSON.stringify({ level, time: new Date().toISOString(), releaseSha, ...fields });
  if (level === "error") console.error(line);
  else console.log(line);
}

export const log = {
  info: (fields: LogFields) => write("info", fields),
  error: (fields: LogFields) => write("error", fields),
};

/** Vercel が付けるリクエスト ID。問い合わせ時の絞り込みに使う。 */
export function requestIdFrom(headers: Headers) {
  return headers.get("x-vercel-id") ?? undefined;
}
