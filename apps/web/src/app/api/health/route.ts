// デプロイ後のスモークテストで、どの版が応答しているかを確かめる（bootstrap 7）。DB には触れない。
export const dynamic = "force-dynamic";

export function GET() {
  return Response.json({ status: "ok", sha: process.env.VERCEL_GIT_COMMIT_SHA ?? "local" });
}
