import { z } from "zod";
import { log, requestIdFrom } from "@/server/log";

// ブラウザ側の例外の報告 API。画面名・種別・SHA のみ受け付ける（bootstrap 8）。
// URL・トークン・入力値・生の例外メッセージは受け取らない。IP 単位のレート制限は Vercel WAF（bootstrap 3.6）。
const reportSchema = z.object({
  screen: z.string().max(100),
  kind: z.enum(["render", "error", "unhandledrejection"]),
  sha: z.string().max(64).optional(),
});

export async function POST(request: Request) {
  const parsed = reportSchema.safeParse(await request.json().catch(() => null));
  if (!parsed.success) return new Response(null, { status: 400 });
  log.error({
    operation: "client_error",
    outcome: parsed.data.kind,
    screen: parsed.data.screen,
    clientSha: parsed.data.sha,
    requestId: requestIdFrom(request.headers),
  });
  return new Response(null, { status: 204 });
}
