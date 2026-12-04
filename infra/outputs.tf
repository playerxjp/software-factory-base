output "repository_url" {
  value = github_repository.this.html_url
}

output "vercel_verification_project_id" {
  value = vercel_project.verification.id
}

output "vercel_production_project_id" {
  value = vercel_project.production.id
}

output "neon_verification_project_id" {
  value = neon_project.verification.id
}

output "neon_production_project_id" {
  value = neon_project.production.id
}

# Actions が QA セッションを起動するときに参照する（bootstrap 9.3）
output "qa_agent_id" {
  value = one(anthropic_beta_agent.qa[*].id)
}

output "qa_environment_id" {
  value = one(anthropic_beta_environment.qa[*].id)
}
