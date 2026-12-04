# infra

GitHub・Vercel・Neon・QA エージェントの設定を Terraform で管理する（[bootstrap.md](../bootstrap.md) 3・9.3 章）。state と plan・apply は HCP Terraform のワークスペースが持つ。手元から apply しない。

組織名・リポジトリ名・トークンなど、アカウント固有の値はリポジトリに書かない。すべて HCP Terraform のワークスペース変数で渡す。

| ファイル | 内容 |
|---|---|
| `versions.tf` | Terraform とプロバイダーの版、HCP Terraform への接続（組織とワークスペースは環境変数） |
| `variables.tf` | アカウント固有の入力。既定値を持たない |
| `github.tf` | リポジトリ設定、Dependabot、secret scanning、デフォルトブランチの ruleset |
| `github_environments.tf` | Actions の環境（preview・staging・production）と、その変数・秘密情報 |
| `vercel.tf` | 検証用・本番の Vercel プロジェクト、ドメイン、環境変数、保護の bypass、WAF |
| `neon.tf` | 検証用（preview-base・staging）と本番の Neon プロジェクト |
| `anthropic.tf` | QA エージェントと実行環境。`enable_qa_agent = true` のときだけ作る |

GitHub の環境に渡す秘密情報（bypass シークレット、各トークン）は HCP Terraform の state にも残る。state を読める人を絞る。

## 初回の準備

以下の `<owner>` は GitHub の Organization（またはユーザー）名、`<repo>` はリポジトリ名、`<hcp-org>` は HCP Terraform の Organization 名。

1. **GitHub のトークンを作る。** Settings → Developer settings → Fine-grained tokens で、Resource owner を `<owner>`、Repository access を `<repo>` だけにする。Repository permissions は **Administration: Read and write**、**Environments: Read and write**、**Secrets: Read and write**、**Variables: Read and write**、**Metadata: Read-only**（自動で付く）。有効期限を設定する。
   Vercel のトークン（Terraform 用、staging デプロイ用、本番デプロイ用）と Neon の API キー（Terraform 用、検証用プロジェクト用、本番プロジェクト用）も、用途ごとに分けて発行する。
2. **ワークスペースを作る。** HCP Terraform の `<hcp-org>` で New → Workspace → **Version Control Workflow** を選び、`<owner>/<repo>` を接続する。
3. **ワークスペースを設定する。**
   - Settings → General → Terraform Version: `mise.toml` と同じ版
   - Settings → Version Control → Terraform Working Directory: `infra`、Automatic Run Triggering: **Only trigger runs when files in specified paths change**（`infra/`）
   - Variables → Workspace variables に次を登録する

     | 種類 | キー | 値 | Sensitive |
     |---|---|---|---|
     | Environment variable | `GITHUB_TOKEN` | 手順 1 のトークン | ✓ |
     | Terraform variable | `github_owner` | `<owner>` | |
     | Terraform variable | `repository_name` | `<repo>` | |
     | Terraform variable | `repository_description` | 任意 | |
     | Environment variable | `VERCEL_API_TOKEN` | Terraform 用の Vercel トークン | ✓ |
     | Environment variable | `NEON_API_KEY` | Terraform 用の Neon API キー | ✓ |
     | Terraform variable | `vercel_team` | Vercel のチーム ID | |
     | Terraform variable | `neon_org_id` | Neon の Organization ID | |
     | Terraform variable | `app_name` | プロジェクト名の接頭辞 | |
     | Terraform variable | `staging_domain`・`production_domain` | 固定ドメイン | |
     | Terraform variable | `better_auth_secret_preview`・`better_auth_secret_production` | `openssl rand -base64 32` で別々に生成 | ✓ |
     | Terraform variable | `seed_user_password` | テストユーザーのパスワード | ✓ |
     | Terraform variable | `neon_api_key_verification`・`neon_api_key_production` | Actions 用の Neon API キー | ✓ |
     | Terraform variable | `vercel_deploy_token_verification`・`vercel_deploy_token_production` | Actions 用の Vercel トークン | ✓ |
     | Terraform variable | `production_reviewer_ids` | 本番の承認者の GitHub ユーザー ID（HCL の list） | |

   QA エージェント（`enable_qa_agent = true`）を使う段階で、環境変数 `ANTHROPIC_API_KEY`（QA 用 workspace のキー、Sensitive）を追加する。

4. **初回の run を確認する。** plan で、`github_repository.this` が **import** され、既存リポジトリにはマージ方式などの **update** だけが出ることを確かめてから apply する。`destroy` が出たら apply しない。Neon はリージョンを後から変えられないため、`neon.tf` の `neon_region` もこの時点で確認する。
5. **Vercel–Neon 連携を追加する。** Vercel の Marketplace で Neon を検証用プロジェクトにつなぎ、Preview ごとにブランチを作る設定にして、分岐元を `preview-base` にする。本番プロジェクトにも Neon をつなぎ、`DATABASE_URL`・`DATABASE_URL_UNPOOLED` を設定させる。

手元から `terraform plan` を試す場合は、`terraform login` の後に `TF_CLOUD_ORGANIZATION=<hcp-org>` と `TF_WORKSPACE=<ワークスペース名>` を環境変数で渡す。

## 変更の流れ

`infra/` を変える PR では、HCP Terraform が speculative plan を PR のチェックに表示する。plan の対象を確認してマージし、デフォルトブランチの run を apply する。CI の `infra` ジョブは `terraform fmt` と `validate` だけを行う。

プロバイダーを更新したら、HCP（linux_amd64）と開発環境の両方のハッシュを記録する。

```sh
terraform providers lock -platform=linux_amd64 -platform=linux_arm64 -platform=darwin_arm64 -platform=darwin_amd64
```
