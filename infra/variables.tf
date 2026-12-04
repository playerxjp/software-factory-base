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
