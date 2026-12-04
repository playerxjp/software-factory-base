# AGENTS.md

人と Claude が同じ手順で開発するための約束。コマンドを変えたらこのファイルを更新する。

## 実行コマンド

非対話環境では `mise exec --` を付けて実行する（例 `mise exec -- pnpm verify`）。

| コマンド | 用途 |
|---|---|
| `bash scripts/bootstrap.sh` | 新しいチェックアウトを開発できる状態にする（ツール導入・依存解決・Lefthook 登録・`setup:dev`） |
| `pnpm setup:dev` | 開発用 DB を用意し、`prisma generate` → `migrate deploy` → `db seed`。再実行しても重複しない |
| `pnpm dev` | 開発サーバー（http://localhost:3000） |
| `pnpm db:migrate --name <内容>` | `schema.prisma` の変更からマイグレーションを作る。開発用 DB でだけ使う |
| `pnpm auth:generate` | Better Auth のモデルを `schema.prisma` に反映する。差分をレビューしてから `db:migrate` |
| `pnpm test` | Vitest の単体テスト |
| `pnpm verify` | `prisma generate` → `biome ci` → 型チェック → `test` → `next build`。PR の必須 CI と同じ |
| `E2E_BASE_URL=<URL> pnpm e2e` | 起動済みアプリに対する Playwright。URL は必ず明示する |
| `E2E_BASE_URL=<URL> pnpm e2e --grep-invert @seed` | サンプルデータのない環境（staging・本番）向け。`@seed` はサンプルデータが必要なテスト |

依存関係を追加するときの注意（pnpm 12）:

- 公開から1日未満のバージョンはインストールできない（`minimumReleaseAge`）。最新版が拒否されたら1つ前の版を使うか、翌日に入れる。
- インストール時にスクリプトを実行するパッケージは `pnpm approve-builds <パッケージ名>` で個別に許可し、`pnpm-workspace.yaml` の `allowBuilds` をレビューに含める。`--all` で一括許可しない。

必要な環境変数は `.env.example` を参照する。`apps/web/.env` は `setup:dev` が作り、コミットしない。

## 実装の約束

- **画面からの更新は Server Actions。** Route Handler は外部から呼ばれる入口（Better Auth、Webhook、`/api/client-errors`）にだけ使う。
- **入力は zod で検証する。** スキーマは `src/features/<feature>/` に置き、画面のフォームでも同じものを使う。
- **認可を最初に確かめる。** DB に触れる前に `src/server/auth/guard.ts` の `requireSession` / `requireMembership` を呼ぶ。画面で操作を隠すだけでは権限の代わりにしない。
- **業務ロジックは `src/features/` に置く。** Server Action と Route Handler は入力検証・認可・呼び出しだけにし、判定や計算は `src/features/` の関数にして Vitest で試す。
- **DB アクセスは `src/server/db/` のクライアントを経由する。** `src/server/db/generated/` を直接 import しない。
- **結果の返し方をそろえる。** Server Action は成功時のデータか、利用者に見せる理由（例 `expired`）を返す。想定外の例外はそのまま投げ、`error.tsx` とログで扱う。
- **ログは構造化する。** サーバー側の主要操作は `src/server/log.ts` の `log.info` / `log.error` で `operation`・`outcome`・`requestId` を出す（`releaseSha` は自動で付く）。URL・トークン・入力値・個人情報はログに出さない。

## DB の約束

- 開発用以外の DB で `prisma migrate reset` などの破壊的なコマンドを実行しない。
- マージ済みのマイグレーションは編集・削除しない。修正は新しいマイグレーションで行う。
- 列の置換は「追加 → データ移行 → 旧列削除」の 3 回のリリースに分ける。データ移行を含む変更は `prisma migrate dev --create-only` で SQL を作って手で直す。
- `prisma`・`@prisma/client`・`@prisma/adapter-pg` は同じバージョンにそろえる。

## コミットと PR

コミットメッセージと PR タイトルは [Conventional Commits](https://www.conventionalcommits.org/ja/v1.0.0/) に従う。`main` へはスカッシュマージで、**PR タイトルがそのままコミットメッセージになる**。CI が PR タイトルを commitlint で検査する。

```text
<type>(<scope>): <summary>
```

| type | 使う場面 |
|---|---|
| `feat` | 利用者に見える機能の追加 |
| `fix` | 不具合の修正。本番依存の脆弱性修正は `fix(deps)` |
| `perf` | 挙動を変えない性能改善 |
| `refactor` | 挙動を変えないコードの整理 |
| `test` / `docs` / `build` / `ci` | テストのみ / 文書のみ / ビルド・依存構成 / `.github/workflows/` |
| `chore` | 上記以外の保守作業（`infra/` を含む） |

- `scope` は `src/features/` のディレクトリ名か領域名（`db`・`infra`・`deps`）。
- `summary` は利用者や開発者にとって何が変わるかを書き、句点で終えない。
- 互換性を壊す変更はタイトルに `!` を付ける（例 `feat(api)!: 招待APIの応答形式を変更`）。

PR の本文には、受け入れ条件ごとに実行したテストと結果、残った確認事項を書く。認証情報・顧客データ・bypass シークレットを PR やログに書かない。

## 権限の範囲

- 開発環境に渡すのは開発・テスト用の認証情報だけ。staging・production の認証情報を使わない。
- マージと公開の判断は人が行う。エージェントは PR を作り、証拠を添えるところまで。
- 実装中に Issue や設計メモの前提が変わったら担当者に確認し、同じ PR で `docs/designdoc/` を更新する。
