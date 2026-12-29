# Adopt existing organization settings and restrict member provisioning.
# The initial plan must import the existing resources and change only
# the explicitly reviewed member creation settings.
resource "github_organization_settings" "this" {
  billing_email = "jambalaya.pyoncafe@outlook.jp"

  has_organization_projects                = true
  has_repository_projects                  = true
  default_repository_permission            = "read"
  members_can_create_repositories          = false
  members_can_create_public_repositories   = false
  members_can_create_private_repositories  = false
  members_can_create_internal_repositories = false
  members_can_fork_private_repositories    = false
  members_can_create_pages                 = false
  members_can_create_public_pages          = false
  members_can_create_private_pages         = false
  web_commit_signoff_required              = false


  lifecycle {
    prevent_destroy = true
    # Profile and billing are deliberately not changed by the baseline.
    ignore_changes = [
      billing_email, name, company, email, twitter_username, location, description, blog,
      # The legacy security enablement settings are closing down. Manage
      # security configurations separately; provider defaults must not
      # overwrite existing organization defaults.
      advanced_security_enabled_for_new_repositories,
      dependabot_alerts_enabled_for_new_repositories,
      dependabot_security_updates_enabled_for_new_repositories,
      dependency_graph_enabled_for_new_repositories,
      secret_scanning_enabled_for_new_repositories,
      secret_scanning_push_protection_enabled_for_new_repositories,
    ]
  }
}

resource "github_actions_organization_permissions" "this" {
  enabled_repositories = "all"
  allowed_actions      = "all"
  sha_pinning_required = false

  lifecycle {
    prevent_destroy = true
  }
}

resource "github_actions_organization_workflow_permissions" "this" {
  organization_slug                = "gh-api-oss"
  default_workflow_permissions     = "read"
  can_approve_pull_request_reviews = false

  lifecycle {
    prevent_destroy = true
  }
}
