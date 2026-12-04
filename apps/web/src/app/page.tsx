import { prisma } from "@/server/db";

// サンプルデータを画面で確認する（bootstrap の開発開始の完了条件）
export const dynamic = "force-dynamic";

export default async function HomePage() {
  const organizations = await prisma.organization.findMany({
    orderBy: { createdAt: "asc" },
    include: { _count: { select: { members: true } } },
  });

  return (
    <main>
      <h1>Software Factory</h1>
      <h2>チーム</h2>
      {organizations.length === 0 ? (
        <p>チームがありません。`pnpm setup:dev` でサンプルデータを投入してください。</p>
      ) : (
        <ul>
          {organizations.map((org) => (
            <li key={org.id}>
              {org.name}（メンバー {org._count.members} 人）
            </li>
          ))}
        </ul>
      )}
    </main>
  );
}
