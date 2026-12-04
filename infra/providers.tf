# 認証情報はすべて HCP Terraform の機密環境変数から渡す。リポジトリには書かない。
#   GITHUB_TOKEN       対象リポジトリだけの fine-grained token（Administration: Read and write）
#   VERCEL_API_TOKEN   Vercel チームのトークン
#   NEON_API_KEY       Neon Organization の API キー
#   ANTHROPIC_API_KEY  QA 用 workspace の API キー（bootstrap 9.3。enable_qa_agent = true のときだけ使う）

provider "github" {
  owner = var.github_owner
}

provider "vercel" {
  team = var.vercel_team
}

provider "neon" {}

provider "anthropic" {}
