# 運用手順

リリース・障害対応・復元の手順（bootstrap 7・8・10）。`<...>` はチームで決めて埋める。

## リリース

1. `main` へのマージごとに、Release Please が Release PR を更新する。
2. 担当者が Release PR をマージすると、タグと GitHub Release ができ、`release` ワークフローの `staging` ジョブが同じコミットを staging に出してスモークテストする。
3. 成功した `release` の実行 ID を控え、Actions から `deploy-production` を **staging_run_id** に指定して起動する。production 環境の承認者が承認すると、タグ・SHA・最新リリースかを照合してから本番へ出す。
4. 本番 DB に未適用のマイグレーションがあれば、適用直前の状態を Neon のブランチ `backup-before-release` に残してから適用する。

### 失敗したとき

- staging の検証や本番 DB の変更が失敗したら、公開を止める。再実行は元のタグと SHA のままで行う。
- `prisma migrate deploy` が途中で失敗したら、`prisma migrate status` で状態を確認する。DB を手で戻した後、`prisma migrate resolve --applied <名前>` か `--rolled-back <名前>` で記録し、修正したマイグレーションを新しいリリースで出す。
- 本番公開後の不具合は、Vercel の Instant Rollback で直前の正常な版に戻す。DB は互換性を保ったまま修正する。

## 障害時の連絡手順

監視を入れていないため、障害は利用者からの問い合わせで知る。初回の本番公開までに埋める。

| 項目 | 内容 |
|---|---|
| 問い合わせ窓口 | `<サポート用メールアドレス>`。エラー画面とフッターから案内する |
| 一次対応 | `<担当>`、代理 `<担当>`。受けたら当日中にログを調べ始める（Vercel Pro のログ保存は 1 日） |
| 切り戻しの判断 | `<担当>`。直前の版に戻すか、機能フラグを切る |
| 利用者への告知 | `<方法>`。文面の承認者 `<担当>` |
| 振り返り | 対応後に Issue を作り、原因・対応・再発防止のテストや手順を残す |

### ログの調べ方

Vercel の Runtime Logs で、対象プロジェクトと環境を選び、`operation`・`outcome`・`requestId`・`releaseSha` で絞り込む。ブラウザの例外は `operation = client_error` で、画面名・種別・SHA が残る。必要なログは個人情報を除いて Issue に書き写す。

## バックアップと復元

本番の Neon は Free プランで、時点を指定して戻せるのは 6 時間まで。

| 状況 | 手順 |
|---|---|
| 6 時間以内の誤操作 | Neon Console の Restore で直前の時点に戻す。戻す前に Time Travel Assist でその時点のデータを読み取り専用で確かめる |
| リリースの DB 変更が原因 | ブランチ `backup-before-release` から復元する |

初回リリース前に staging で両方を一度ずつ試し、所要時間をここに記録する。

| 手順 | 試した日 | 所要時間 |
|---|---|---|
| 時点指定の復元 |  |  |
| バックアップ用ブランチからの復元 |  |  |
