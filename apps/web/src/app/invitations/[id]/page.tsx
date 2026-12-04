import { invitationStatus } from "@/features/invitation/expiry";
import { prisma } from "@/server/db";

export const dynamic = "force-dynamic";

// 招待リンクを開いた利用者に、期限切れの理由を伝える（docs/designdoc/invitation-expiry.md）
export default async function InvitationPage({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  const invitation = await prisma.invitation.findUnique({
    where: { id },
    include: { organization: true },
  });

  if (!invitation) {
    return (
      <main>
        <h1>招待が見つかりません</h1>
      </main>
    );
  }

  const status = invitationStatus(invitation.createdAt, new Date());
  if (status === "expired") {
    return (
      <main>
        <h1>この招待は期限切れです</h1>
        <p>
          招待リンクの有効期限は発行から24時間です。{invitation.organization.name} の管理者に再招待を依頼してください。
        </p>
      </main>
    );
  }

  return (
    <main>
      <h1>{invitation.organization.name} への招待</h1>
      <p>ログインすると参加できます。</p>
    </main>
  );
}
