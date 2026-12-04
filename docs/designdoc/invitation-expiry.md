# 招待リンクを24時間で失効させる

- Issue: （リンクを記入）
- 状態: 記入例

## 背景と目的

招待リンクが無期限に使えると、転送されたリンクから意図しない人がチームに参加できる。発行から24時間で失効させる。

## 採用した方法

- Better Auth organization プラグインの `invitationExpiresIn` を 86400 秒にする（`src/server/auth/index.ts`）。
- 期限の判定は `src/features/invitation/expiry.ts` の `invitationStatus` に置く。起点は発行時刻、判定はサーバー時刻。発行から24時間の直前までは有効、ちょうどとその後は期限切れ。
- 参加 API ではメンバーを作成する前に期限を判定する。画面の表示だけで止めない。

## 画面

| 状態 | 表示 | 次に取れる操作 |
|---|---|---|
| 有効 | チーム名と参加の案内 | ログインして参加 |
| 期限切れ | 「この招待は期限切れです」と有効期限の説明 | チームの管理者に再招待を依頼 |

## 公開前に発行済みのリンク

（既存リンクにも期限を適用するか、移行対象と確認方法をここに書く）

## 受け入れ条件と証拠

| 受け入れ条件 | PRで確認する証拠 |
|---|---|
| 発行から24時間の直前までは参加できる。 | `expiry.test.ts` と参加APIのテスト |
| 24時間ちょうど、およびその直後は参加できない。 | 境界時刻でAPIが拒否し、メンバー数が増えないテスト |
| 期限切れの理由が利用者に伝わる。 | `tests/e2e/smoke.spec.ts` の実行結果 |

## 成功指標

```sql
-- 発行した招待のうち、期限内に承諾された割合（週次）
select date_trunc('week', "createdAt") as week,
       avg(case when status = 'accepted' then 1.0 else 0.0 end) as accepted_rate
from invitation
group by 1
order by 1;
```
