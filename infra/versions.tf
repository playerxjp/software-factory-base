terraform {
  # mise.toml の Terraform と同じ系列。HCP Terraform ワークスペースの実行バージョンも合わせる。
  required_version = "~> 1.17.0"

  # state と実行は HCP Terraform のワークスペースが持つ（bootstrap 3.1）。
  # 組織名とワークスペース名はリポジトリに書かず、環境変数 TF_CLOUD_ORGANIZATION と TF_WORKSPACE で渡す。
  cloud {}

  required_providers {
    github = {
      source  = "integrations/github"
      version = "6.13.0"
    }
  }
}
