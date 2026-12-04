# GitHub Actions の環境ごとの変数と秘密情報（bootstrap 3.4）。
# リポジトリ全体ではなく環境ごとに登録し、production には承認者を付ける。Dependabot の PR には渡さない。
# ここで渡す値は HCP Terraform の state にも残るため、state の閲覧権限を絞る。

resource "github_repository_environment" "preview" {
  repository  = github_repository.this.name
  environment = "preview"
}

resource "github_repository_environment" "staging" {
  repository  = github_repository.this.name
  environment = "staging"

  deployment_branch_policy {
    protected_branches     = true
    custom_branch_policies = false
  }
}

resource "github_repository_environment" "production" {
  repository          = github_repository.this.name
  environment         = "production"
  prevent_self_review = false

  reviewers {
    users = var.production_reviewer_ids
  }

  deployment_branch_policy {
    protected_branches     = true
    custom_branch_policies = false
  }
}

locals {
  # 環境ごとの変数（秘密情報ではないもの）
  environment_variables = {
    preview = {
      VERCEL_ORG_ID     = var.vercel_team
      VERCEL_PROJECT_ID = vercel_project.verification.id
      NEON_PROJECT_ID   = neon_project.verification.id
      NEON_BASE_BRANCH  = "preview-base"
    }
    staging = {
      VERCEL_ORG_ID     = var.vercel_team
      VERCEL_PROJECT_ID = vercel_project.verification.id
      NEON_PROJECT_ID   = neon_project.verification.id
      NEON_BRANCH       = neon_branch.staging.name
      STAGING_URL       = "https://${var.staging_domain}"
    }
    production = {
      VERCEL_ORG_ID     = var.vercel_team
      VERCEL_PROJECT_ID = vercel_project.production.id
      NEON_PROJECT_ID   = neon_project.production.id
      NEON_BRANCH       = "production"
      PRODUCTION_URL    = "https://${var.production_domain}"
    }
  }

  environment_variable_entries = merge([
    for env, vars in local.environment_variables : {
      for key, value in vars : "${env}/${key}" => { environment = env, key = key, value = value }
    }
  ]...)
}

resource "github_actions_environment_variable" "this" {
  for_each = local.environment_variable_entries

  repository    = github_repository.this.name
  environment   = each.value.environment
  variable_name = each.value.key
  value         = each.value.value

  depends_on = [
    github_repository_environment.preview,
    github_repository_environment.staging,
    github_repository_environment.production,
  ]
}

# --- 秘密情報。Vercel と Neon のトークンは環境ごとに別のものを発行して渡す ---

resource "github_actions_environment_secret" "preview_bypass" {
  repository  = github_repository.this.name
  environment = github_repository_environment.preview.environment
  secret_name = "VERCEL_AUTOMATION_BYPASS_SECRET"
  value       = vercel_project_protection_bypass.playwright.secret
}

resource "github_actions_environment_secret" "staging_bypass" {
  repository  = github_repository.this.name
  environment = github_repository_environment.staging.environment
  secret_name = "VERCEL_AUTOMATION_BYPASS_SECRET"
  value       = vercel_project_protection_bypass.playwright.secret
}

resource "github_actions_environment_secret" "preview_seed_password" {
  repository  = github_repository.this.name
  environment = github_repository_environment.preview.environment
  secret_name = "SEED_USER_PASSWORD"
  value       = var.seed_user_password
}

resource "github_actions_environment_secret" "neon_api_key" {
  for_each = {
    preview    = var.neon_api_key_verification
    staging    = var.neon_api_key_verification
    production = var.neon_api_key_production
  }

  repository  = github_repository.this.name
  environment = each.key
  secret_name = "NEON_API_KEY"
  value       = each.value

  depends_on = [
    github_repository_environment.preview,
    github_repository_environment.staging,
    github_repository_environment.production,
  ]
}

resource "github_actions_environment_secret" "vercel_token" {
  for_each = {
    staging    = var.vercel_deploy_token_verification
    production = var.vercel_deploy_token_production
  }

  repository  = github_repository.this.name
  environment = each.key
  secret_name = "VERCEL_TOKEN"
  value       = each.value

  depends_on = [
    github_repository_environment.staging,
    github_repository_environment.production,
  ]
}
