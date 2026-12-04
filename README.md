# software-factory-base

少人数で Web サービスを立ち上げるための TypeScript モノレポの参考実装。設計の全体像と理由は [bootstrap.md](bootstrap.md)、開発の約束は [AGENTS.md](AGENTS.md) を参照する。

Next.js 16 · Prisma ORM 7 · Better Auth · PostgreSQL · Vitest · Playwright · Biome · Lefthook · commitlint · mise

## はじめる

### Dev Container（推奨）

1. Docker を起動する。
2. このリポジトリを clone し、VS Code で開く。
3. コマンドパレットから **Dev Containers: Reopen in Container** を実行する。作成時に `scripts/bootstrap.sh` が依存解決・Lefthook 登録・開発用 DB の準備・サンプルデータ投入まで行う。
4. ターミナルで `pnpm dev` を実行し、http://localhost:3000 を開く。「サンプルチーム」が表示されれば準備完了。

### ホストで直接開発する

[mise](https://mise.jdx.dev/getting-started.html) と Docker を入れてから:

```sh
bash scripts/bootstrap.sh   # PostgreSQL は docker compose で起動する
mise exec -- pnpm dev
```

## よく使うコマンド

| コマンド | 内容 |
|---|---|
| `pnpm dev` | 開発サーバー |
| `pnpm verify` | PR の必須 CI と同じ検証（lint・型・単体テスト・ビルド） |
| `pnpm db:migrate --name <内容>` | マイグレーションを作る |
| `E2E_BASE_URL=http://localhost:3000 pnpm e2e` | Playwright のスモークテスト |

サンプルのログインユーザーは `.env.example` の `SEED_USER_EMAIL` / `SEED_USER_PASSWORD`。

## ディレクトリ

```text
apps/web/              Next.js アプリ（画面・API）
  src/app/             画面と API の入口
  src/features/        機能ごとの業務ロジックと単体テスト
  src/server/db/       Prisma Client
  src/server/auth/     Better Auth の設定と権限確認
  src/server/log.ts    構造化ログ
  prisma/              スキーマ・マイグレーション・シード
tests/e2e/             Playwright
scripts/               開発環境とクラウド環境の準備
docs/designdoc/        機能ごとの設計メモ（_template.md から作る）
docs/operations.md     リリース・障害対応・復元の手順
infra/                 Terraform（GitHub・Vercel・Neon・QA エージェント）
.github/workflows/     ci（全 PR）、preview-checks・release・deploy-production（既定では動かない）
```

## サンプルとしての位置づけ

このリポジトリは bootstrap.md の参考実装で、外部サービスには接続していない。手順 1〜2（ローカル開発と CI）は動作を確認済み。手順 3 以降（Vercel・Neon・リリース・QA）は**コードだけ**を置いており、このリポジトリでは実行していない。

| bootstrap | ファイル | このリポジトリでの状態 |
|---|---|---|
| 1〜2 | アプリ、`compose.yaml`、`.devcontainer/`、`ci.yml` | 動作確認済み（Dev Container は未確認） |
| 3 | `infra/*.tf`、`.github/dependabot.yml` | `terraform validate` のみ。apply していない |
| 5 | `scripts/claude-cloud-setup.sh` | 未実行 |
| 6.1・6.2 | `preview-checks.yml` | 無効 |
| 7 | `release.yml`、`deploy-production.yml`、`release-please-config.json` | 無効 |
| 8 | `src/server/log.ts`、`ClientErrorReporter`、`docs/operations.md` | 単体では動作。連絡手順は空欄 |
| 9.3 | `infra/anthropic.tf` | `enable_qa_agent = false` で何も作らない |
| 9.2 | QA セッションを起動するワークフロー | 含めていない |

### 自分の環境で使うには

1. [infra/README.md](infra/README.md) の手順で HCP Terraform のワークスペースと変数を用意し、apply する。GitHub の環境（preview・staging・production）と、その変数・秘密情報も Terraform が作る。
2. Vercel の Marketplace で Neon 連携を検証用プロジェクトに追加し、PR ごとのブランチの分岐元を `preview-base` にする。
3. Release Please 用の GitHub App を作って対象リポジトリだけにインストールし、リポジトリ変数 `RELEASE_APP_CLIENT_ID` と秘密情報 `RELEASE_APP_PRIVATE_KEY` を登録する。
4. リポジトリ変数 `ENABLE_DEPLOYMENT_WORKFLOWS` を `true` にすると、`preview-checks`・`release`・`deploy-production` が動き始める。
5. `docs/operations.md` の空欄（問い合わせ窓口・担当者）を埋める。

## ライセンス

[MIT](LICENSE)
