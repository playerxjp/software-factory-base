variable "github_owner" {
  description = "リポジトリを所有する GitHub Organization"
  type        = string
  default     = "playerxjp"
}

variable "repository_name" {
  description = "管理対象のリポジトリ名"
  type        = string
  default     = "software-factory-base"
}
