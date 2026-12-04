import { describe, expect, it } from "vitest";
import { INVITATION_TTL_SECONDS, invitationStatus } from "./expiry";

const issuedAt = new Date("2026-12-01T00:00:00.000Z");
const at = (offsetMs: number) => new Date(issuedAt.getTime() + offsetMs);
const ttlMs = INVITATION_TTL_SECONDS * 1000;

describe("invitationStatus", () => {
  it("発行直後は有効", () => {
    expect(invitationStatus(issuedAt, at(0))).toBe("valid");
  });

  it("24時間の直前までは有効", () => {
    expect(invitationStatus(issuedAt, at(ttlMs - 1))).toBe("valid");
  });

  it("24時間ちょうどで期限切れ", () => {
    expect(invitationStatus(issuedAt, at(ttlMs))).toBe("expired");
  });

  it("24時間の直後も期限切れ", () => {
    expect(invitationStatus(issuedAt, at(ttlMs + 1))).toBe("expired");
  });
});
