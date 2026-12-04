# infra

GitHub・Vercel・Neon の設定を Terraform で管理する（[bootstrap.md](../bootstrap.md) 3 章）。state と plan・apply は HCP Terraform の `playerx/software-factory-base` ワークスペースが持つ。手元から apply しない。

| ファイル | 内容 |
|---|---|
| `versions.tf` | Terraform とプロバイダーの版、HCP Terraform の接続先 |
| `github.tf` | リポジトリ設定、Dependabot、secret scanning、`main` の ruleset |

## 初回の準備

1. **GitHub のトークンを作る。** Settings → Developer settings → Fine-grained tokens で、Resource owner を `playerxjp`、Repository access を `software-factory-base` だけにする。Repository permissions は **Administration: Read and write** と **Metadata: Read-only**（自動で付く）。有効期限を設定する。
2. **ワークスペースを作る。** HCP Terraform の `playerx` で New → Workspace → **Version Control Workflow** を選び、GitHub の `playerxjp/software-factory-base` を接続する。名前は `software-factory-base`。
3. **ワークスペースを設定する。**
   - Settings → General → Terraform Version: `1.17.3`（`mise.toml` と同じ）
   - Settings → Version Control → Terraform Working Directory: `infra`、Automatic Run Triggering: **Only trigger runs when files in specified paths change**（`infra/`）
   - Variables → Workspace variables に **Environment variable** `GITHUB_TOKEN` を **Sensitive** で登録する（値は手順 1 のトークン）
4. **初回の run を確認する。** `main` へのマージ後の plan で、`github_repository.this` が **import** され、マージ方式などの差分だけが **update** になることを確かめてから apply する。`destroy` が出たら apply しない。

## 変更の流れ

`infra/` を変える PR では、HCP Terraform が speculative plan を PR のチェックに表示する。plan の対象を確認してマージし、`main` の run を apply する。CI の `infra` ジョブは `terraform fmt` と `validate` だけを行う。

プロバイダーを更新したら、HCP（linux_amd64）と開発環境の両方のハッシュを記録する。

```sh
terraform providers lock -platform=linux_amd64 -platform=linux_arm64 -platform=darwin_arm64 -platform=darwin_amd64
```
