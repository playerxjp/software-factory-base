/** 招待の有効期限。起点は発行時刻、判定はサーバー時刻（docs/designdoc/invitation-expiry.md）。 */
export const INVITATION_TTL_SECONDS = 24 * 60 * 60;

export type InvitationStatus = "valid" | "expired";

/** 発行から 24 時間の直前までは有効。ちょうど、およびその後は期限切れ。 */
export function invitationStatus(issuedAt: Date, now: Date): InvitationStatus {
  const expiresAt = issuedAt.getTime() + INVITATION_TTL_SECONDS * 1000;
  return now.getTime() < expiresAt ? "valid" : "expired";
}
