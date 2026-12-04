import { expect, test } from "@playwright/test";

// 主要操作のスモークテスト。起動済みのアプリ（E2E_BASE_URL）に対して実行する（bootstrap 1.7・6.1）。
// @seed は開発用 DB と PR 専用 DB のサンプルデータが必要なテスト。staging と本番では --grep-invert @seed で外す。

test("ヘルスチェックが応答する", async ({ request }) => {
  const response = await request.get("/api/health");
  expect(response.ok()).toBe(true);
  expect(await response.json()).toMatchObject({ status: "ok" });
});

test("セキュリティヘッダーが付いている", async ({ request }) => {
  const response = await request.get("/");
  expect(response.headers()["x-content-type-options"]).toBe("nosniff");
  expect(response.headers()["content-security-policy-report-only"]).toContain("frame-ancestors 'none'");
});

test("サンプルデータのチームが表示される", { tag: "@seed" }, async ({ page }) => {
  await page.goto("/");
  await expect(page.getByRole("heading", { name: "Software Factory" })).toBeVisible();
  await expect(page.getByText("サンプルチーム")).toBeVisible();
});

test("期限切れの招待を開くと理由が表示される", { tag: "@seed" }, async ({ page }) => {
  await page.goto("/invitations/seed-expired-invitation");
  await expect(page.getByRole("heading", { name: "この招待は期限切れです" })).toBeVisible();
  await expect(page.getByText("有効期限は発行から24時間")).toBeVisible();
});
