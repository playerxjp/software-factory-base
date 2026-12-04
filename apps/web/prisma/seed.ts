import "dotenv/config";
import { auth } from "../src/server/auth";
import { prisma } from "../src/server/db";

// 開発用 DB と PR 専用 DB にだけテストユーザーとチームを作る（bootstrap 1.6）。
// 何度実行しても重複しない。パスワードは環境変数から受け取り、リポジトリに書かない。

const SAMPLE_ORG = { name: "サンプルチーム", slug: "sample-team" };

async function main() {
  if (process.env.VERCEL_ENV === "production") {
    throw new Error("seed must not run against staging or production");
  }
  const email = process.env.SEED_USER_EMAIL;
  const password = process.env.SEED_USER_PASSWORD;
  if (!email || !password) {
    throw new Error("SEED_USER_EMAIL and SEED_USER_PASSWORD are required");
  }

  let user = await prisma.user.findUnique({ where: { email } });
  if (!user) {
    const result = await auth.api.signUpEmail({ body: { email, password, name: "サンプル オーナー" } });
    user = await prisma.user.findUniqueOrThrow({ where: { id: result.user.id } });
    console.log(`created user ${email}`);
  }

  let org = await prisma.organization.findUnique({ where: { slug: SAMPLE_ORG.slug } });
  if (!org) {
    await auth.api.createOrganization({ body: { ...SAMPLE_ORG, userId: user.id } });
    org = await prisma.organization.findUniqueOrThrow({ where: { slug: SAMPLE_ORG.slug } });
    console.log(`created organization ${SAMPLE_ORG.slug}`);
  }

  // 期限切れ画面を確かめるための招待（発行から 25 時間前）
  const expiredId = "seed-expired-invitation";
  const issuedAt = new Date(Date.now() - 25 * 60 * 60 * 1000);
  await prisma.invitation.upsert({
    where: { id: expiredId },
    update: {},
    create: {
      id: expiredId,
      organizationId: org.id,
      email: "invitee@example.com",
      role: "member",
      status: "pending",
      createdAt: issuedAt,
      expiresAt: new Date(issuedAt.getTime() + 24 * 60 * 60 * 1000),
      inviterId: user.id,
    },
  });
}

main()
  .then(() => prisma.$disconnect())
  .catch(async (error) => {
    console.error(error);
    await prisma.$disconnect();
    process.exit(1);
  });
