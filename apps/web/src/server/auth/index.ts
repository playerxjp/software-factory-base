import { betterAuth } from "better-auth";
import { prismaAdapter } from "better-auth/adapters/prisma";
import { nextCookies } from "better-auth/next-js";
import { organization } from "better-auth/plugins";
import { INVITATION_TTL_SECONDS } from "@/features/invitation/expiry";
import { prisma } from "@/server/db";

// Preview ではデプロイごとに変わる URL を VERCEL_URL から組み立てる（bootstrap 1.6）
function resolveBaseURL() {
  if (process.env.BETTER_AUTH_URL) return process.env.BETTER_AUTH_URL;
  if (process.env.VERCEL_URL) return `https://${process.env.VERCEL_URL}`;
  return "http://localhost:3000";
}

// 公開リポジトリの .env.example の値のままデプロイされるのを防ぐ（bootstrap 3.4）
if (
  process.env.VERCEL_ENV &&
  (!process.env.BETTER_AUTH_SECRET || process.env.BETTER_AUTH_SECRET.startsWith("change-me"))
) {
  throw new Error("BETTER_AUTH_SECRET must be set to an environment-specific random value on Vercel");
}

export const auth = betterAuth({
  baseURL: resolveBaseURL(),
  database: prismaAdapter(prisma, { provider: "postgresql" }),
  emailAndPassword: { enabled: true },
  // サーバーレスではメモリ保存が効かないため DB に保存する（bootstrap 1.6）
  rateLimit: {
    enabled: true,
    storage: "database",
    customRules: {
      "/sign-in/email": { window: 60, max: 5 },
      "/organization/accept-invitation": { window: 60, max: 5 },
    },
  },
  plugins: [
    organization({ invitationExpiresIn: INVITATION_TTL_SECONDS }),
    // Server Action から Cookie を設定するため最後に置く
    nextCookies(),
  ],
});
