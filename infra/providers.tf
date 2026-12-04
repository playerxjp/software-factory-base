# 認証は HCP Terraform の機密環境変数 GITHUB_TOKEN から渡す。
# 対象リポジトリだけに権限を限定した fine-grained token（Administration: Read and write）を使う。
provider "github" {
  owner = var.github_owner
}
