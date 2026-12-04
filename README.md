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
  prisma/              スキーマ・マイグレーション・シード
tests/e2e/             Playwright
scripts/               開発環境の準備
docs/designdoc/        機能ごとの設計メモ
infra/                 Terraform（未作成。bootstrap 3 章）
```

## このリポジトリでまだ用意していないもの

bootstrap.md の手順 1〜2 までを実装している。次は手順 3 以降で追加する。

- `infra/` の Terraform（GitHub・Vercel・Neon）と、ruleset による必須チェックの登録
- secret scanning・push protection・Dependabot security updates の有効化（現在は無効。`infra/github.tf` で管理する）
- `.github/dependabot.yml`、Preview 検証、Release Please のワークフロー
- 障害時の連絡手順（bootstrap 8）

## ライセンス

[MIT](LICENSE)
