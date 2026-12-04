terraform {
  # mise.toml の Terraform と同じ系列。HCP Terraform ワークスペースの実行バージョンも合わせる。
  required_version = "~> 1.17.0"

  # state と実行は HCP Terraform のワークスペースが持つ（bootstrap 3.1）
  cloud {
    organization = "playerx"

    workspaces {
      name = "software-factory-base"
    }
  }

  required_providers {
    github = {
      source  = "integrations/github"
      version = "6.13.0"
    }
  }
}
