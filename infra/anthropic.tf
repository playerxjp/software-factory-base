# QA エージェントの設定（bootstrap 9.3）。
# Console でブラウザ検証が通ってから enable_qa_agent = true にする。それまでは何も作らない。
# 認証は HCP の機密環境変数 ANTHROPIC_API_KEY（QA 用 workspace のキー）。後で OIDC 連携に置き換える。

resource "anthropic_beta_environment" "qa" {
  count = var.enable_qa_agent ? 1 : 0

  name        = "${var.app_name}-qa"
  description = "PR の Preview を agent-browser で探索する QA 用の実行環境"

  config = {
    cloud = {
      # Preview と staging 以外へは通信しない
      networking = {
        limited = {
          allowed_hosts          = [var.qa_allowed_host, var.staging_domain]
          allow_package_managers = true
          allow_mcp_servers      = false
        }
      }
      packages = {
        npm = ["agent-browser"]
      }
    }
  }
}

resource "anthropic_beta_agent" "qa" {
  count = var.enable_qa_agent ? 1 : 0

  name        = "${var.app_name}-qa"
  description = "UI を変更した PR で、利用者の目的を 1 つ選んで探索する（bootstrap 6.3）"

  model = {
    id = var.qa_model
  }

  system = <<-EOT
    あなたは Web アプリの QA 担当です。渡された Preview URL、Issue の受け入れ条件、設計メモ、利用者の目的をもとに、agent-browser で実際の画面を操作します。
    どこを押すかは自分で決め、画面の案内だけで目的を達成できるかを確かめます。

    受け入れ条件ごとに、結果を次のどれかで報告します。
    - 確認済み: 実行した操作と観察できた結果
    - 期待と異なる: 期待した挙動、実際の表示、再現手順
    - 確認不能: 止まった手順と未確認の受け入れ条件（ログイン失敗やタイムアウトを含む。成功扱いにしない）

    報告には対象コミット SHA と、判断の根拠になったスクリーンショットまたは操作記録を添えます。
    bypass シークレット、パスワード、トークン、個人情報を報告やスクリーンショットに含めません。
  EOT

  tools = [{
    agent_toolset_20260401 = {
      default_config = {
        enabled = false
      }
      configs = [
        { bash = { enabled = true } },
        { read = { enabled = true } },
        { write = { enabled = true } },
      ]
    }
  }]
}
