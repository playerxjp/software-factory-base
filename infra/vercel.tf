# Vercel のプロジェクト（bootstrap 3.1・3.4・3.5）。
# 検証用: PR の Preview と、固定 staging（production ターゲット）。本番: 本番ドメインだけ。

locals {
  vercel_regions = ["sin1"] # Neon のシンガポールとそろえる
  # mise.toml の Node.js メジャーとそろえる。Vercel が対応していない版なら apply が失敗するので、初回に照合する（bootstrap 1.1）
  node_version = "26.x"
}

resource "vercel_project" "verification" {
  name           = "${var.app_name}-verification"
  framework      = "nextjs"
  root_directory = "apps/web"
  node_version   = local.node_version

  git_repository = {
    type = "github"
    repo = "${var.github_owner}/${var.repository_name}"
  }

  # Git 連携は PR の Preview にだけ使う。main の自動デプロイは止め、staging への公開はリリースジョブに一本化する。
  # ignore_command が 0 で終わるとビルドを省略する。
  ignore_command = "[ \"$VERCEL_ENV\" = \"production\" ]"

  # チームのメンバー以外は Preview と staging を開けない。
  # standard_protection は独自ドメイン（staging_domain）を守らない。守るには all_deployments（プランにより追加料金）を使う。
  vercel_authentication = {
    deployment_type = var.verification_protection
  }

  # fork からの PR では秘密情報を含むビルドを自動で走らせない
  git_fork_protection = true

  resource_config = {
    function_default_regions = local.vercel_regions
  }

  automatically_expose_system_environment_variables = true
}

resource "vercel_project_domain" "staging" {
  project_id = vercel_project.verification.id
  domain     = var.staging_domain
}

resource "vercel_project" "production" {
  name           = "${var.app_name}-production"
  framework      = "nextjs"
  root_directory = "apps/web"
  node_version   = local.node_version

  # 本番プロジェクトには Git 連携を接続しない。公開は承認された本番ジョブだけが行う（bootstrap 3.1・7）

  resource_config = {
    function_default_regions = local.vercel_regions
  }

  automatically_expose_system_environment_variables = true
}

resource "vercel_project_domain" "production" {
  project_id = vercel_project.production.id
  domain     = var.production_domain
}

# --- 環境変数（bootstrap 3.4）。DATABASE_URL・DATABASE_URL_UNPOOLED は Vercel–Neon 連携が設定する ---

resource "vercel_project_environment_variable" "verification_auth_secret" {
  project_id = vercel_project.verification.id
  key        = "BETTER_AUTH_SECRET"
  value      = var.better_auth_secret_preview
  target     = ["preview", "production"]
  sensitive  = true
}

# Preview は BETTER_AUTH_URL を置かず、アプリが VERCEL_URL から組み立てる
resource "vercel_project_environment_variable" "staging_auth_url" {
  project_id = vercel_project.verification.id
  key        = "BETTER_AUTH_URL"
  value      = "https://${var.staging_domain}"
  target     = ["production"]
  sensitive  = false
}

resource "vercel_project_environment_variable" "preview_seed_email" {
  project_id = vercel_project.verification.id
  key        = "SEED_USER_EMAIL"
  value      = "owner@example.com"
  target     = ["preview"]
  sensitive  = false
}

resource "vercel_project_environment_variable" "preview_seed_password" {
  project_id = vercel_project.verification.id
  key        = "SEED_USER_PASSWORD"
  value      = var.seed_user_password
  target     = ["preview"]
  sensitive  = true
}

resource "vercel_project_environment_variable" "production_auth_secret" {
  project_id = vercel_project.production.id
  key        = "BETTER_AUTH_SECRET"
  value      = var.better_auth_secret_production
  target     = ["production"]
  sensitive  = true
}

resource "vercel_project_environment_variable" "production_auth_url" {
  project_id = vercel_project.production.id
  key        = "BETTER_AUTH_URL"
  value      = "https://${var.production_domain}"
  target     = ["production"]
  sensitive  = false
}

# --- 自動テスト用の保護の通過（bootstrap 3.5）。用途ごとに分け、漏れたらその用途だけ無効にする ---
# 本番プロジェクトには作らない。

resource "vercel_project_protection_bypass" "playwright" {
  project_id = vercel_project.verification.id
  note       = "Playwright (GitHub Actions)"
}

resource "vercel_project_protection_bypass" "qa_agent" {
  count      = var.enable_qa_agent ? 1 : 0
  project_id = vercel_project.verification.id
  note       = "QA agent (Managed Agents)"
}

# --- 入口のレート制限（bootstrap 3.6）。最初は log で閾値を確かめてから deny に切り替える ---

resource "vercel_firewall_config" "production" {
  project_id = vercel_project.production.id

  rules {
    rule {
      name        = "rate-limit-client-errors"
      description = "ブラウザ例外の報告 API を IP 単位で制限する"
      condition_group = [{
        conditions = [{
          type  = "path"
          op    = "eq"
          value = "/api/client-errors"
        }]
      }]
      action = {
        action = var.firewall_action
        rate_limit = {
          algo   = "fixed_window"
          window = 60
          limit  = 30
          keys   = ["ip"]
          action = var.firewall_action
        }
      }
    }
  }
}
