# infra

GitHub・Vercel・Neon の設定を Terraform で管理する（[bootstrap.md](../bootstrap.md) 3 章）。state と plan・apply は HCP Terraform のワークスペースが持つ。手元から apply しない。

組織名・リポジトリ名・トークンなど、アカウント固有の値はリポジトリに書かない。すべて HCP Terraform のワークスペース変数で渡す。

| ファイル | 内容 |
|---|---|
| `versions.tf` | Terraform とプロバイダーの版、HCP Terraform への接続（組織とワークスペースは環境変数） |
| `variables.tf` | アカウント固有の入力。既定値を持たない |
| `github.tf` | リポジトリ設定、Dependabot、secret scanning、デフォルトブランチの ruleset |

## 初回の準備

以下の `<owner>` は GitHub の Organization（またはユーザー）名、`<repo>` はリポジトリ名、`<hcp-org>` は HCP Terraform の Organization 名。

1. **GitHub のトークンを作る。** Settings → Developer settings → Fine-grained tokens で、Resource owner を `<owner>`、Repository access を `<repo>` だけにする。Repository permissions は **Administration: Read and write** と **Metadata: Read-only**（自動で付く）。有効期限を設定する。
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

4. **初回の run を確認する。** `main` へのマージ後の plan で、`github_repository.this` が **import** され、マージ方式などの差分だけが **update** になることを確かめてから apply する。`destroy` が出たら apply しない。

手元から `terraform plan` を試す場合は、`terraform login` の後に `TF_CLOUD_ORGANIZATION=<hcp-org>` と `TF_WORKSPACE=<ワークスペース名>` を環境変数で渡す。

## 変更の流れ

`infra/` を変える PR では、HCP Terraform が speculative plan を PR のチェックに表示する。plan の対象を確認してマージし、デフォルトブランチの run を apply する。CI の `infra` ジョブは `terraform fmt` と `validate` だけを行う。

プロバイダーを更新したら、HCP（linux_amd64）と開発環境の両方のハッシュを記録する。

```sh
terraform providers lock -platform=linux_amd64 -platform=linux_arm64 -platform=darwin_arm64 -platform=darwin_amd64
```
