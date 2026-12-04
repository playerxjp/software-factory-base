# アカウント固有の値は既定値を持たせず、HCP Terraform のワークスペース変数（Terraform variable）で渡す。

variable "github_owner" {
  description = "リポジトリを所有する GitHub の Organization またはユーザー"
  type        = string
}

variable "repository_name" {
  description = "管理対象のリポジトリ名"
  type        = string
}

variable "repository_description" {
  description = "リポジトリの説明"
  type        = string
  default     = ""
}

variable "repository_visibility" {
  description = "public または private"
  type        = string
  default     = "public"

  validation {
    condition     = contains(["public", "private"], var.repository_visibility)
    error_message = "repository_visibility must be public or private."
  }
}

# --- Vercel・Neon（bootstrap 3.1・3.4） ---

variable "vercel_team" {
  description = "Vercel のチーム ID または slug"
  type        = string
}

variable "neon_org_id" {
  description = "Neon の Organization ID"
  type        = string
}

variable "app_name" {
  description = "Vercel プロジェクトと Neon プロジェクトの名前の接頭辞"
  type        = string
}

variable "staging_domain" {
  description = "検証用プロジェクトの固定 staging ドメイン（例 staging.example.com）"
  type        = string
}

variable "production_domain" {
  description = "本番ドメイン（例 app.example.com）"
  type        = string
}

variable "better_auth_secret_preview" {
  description = "Preview と staging の BETTER_AUTH_SECRET（openssl rand -base64 32）"
  type        = string
  sensitive   = true
}

variable "better_auth_secret_production" {
  description = "本番の BETTER_AUTH_SECRET。本番プロジェクトにだけ置く"
  type        = string
  sensitive   = true
}

variable "seed_user_password" {
  description = "PR 専用 DB の seed と Playwright が使うテストユーザーのパスワード。Preview にだけ置く"
  type        = string
  sensitive   = true
}

# --- QA エージェント（bootstrap 9.3） ---

variable "enable_qa_agent" {
  description = "Managed Agents の QA 設定を作るか。ブラウザ検証が通るまで false のままにする"
  type        = bool
  default     = false
}

variable "verification_protection" {
  description = "検証用プロジェクトの Vercel Authentication。独自ドメインの staging も守るなら all_deployments"
  type        = string
  default     = "standard_protection"
}

variable "firewall_action" {
  description = "WAF のレート制限の動作。最初は log、閾値を確かめてから deny"
  type        = string
  default     = "log"
}

# --- GitHub Actions の環境（bootstrap 3.4・7） ---

variable "production_reviewer_ids" {
  description = "production 環境の承認者（GitHub のユーザー ID）"
  type        = list(number)
  default     = []
}

variable "neon_api_key_verification" {
  description = "検証用 Neon プロジェクトだけを操作できる API キー（Preview の検証と staging のマイグレーション）"
  type        = string
  sensitive   = true
}

variable "neon_api_key_production" {
  description = "本番 Neon プロジェクトの API キー。production 環境にだけ置く"
  type        = string
  sensitive   = true
}

variable "vercel_deploy_token_verification" {
  description = "staging へのデプロイに使う Vercel トークン"
  type        = string
  sensitive   = true
}

variable "vercel_deploy_token_production" {
  description = "本番へのデプロイに使う Vercel トークン。production 環境にだけ置く"
  type        = string
  sensitive   = true
}

variable "qa_model" {
  description = "QA エージェントのモデル"
  type        = string
  default     = "claude-sonnet-5-5"
}

variable "qa_allowed_host" {
  description = "QA エージェントが開ける Preview のホスト（例 <app>-verification-<team>.vercel.app のワイルドカード）"
  type        = string
  default     = "*.vercel.app"
}
