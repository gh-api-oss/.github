resource "github_team" "administrators" {
  name        = "administrators"
  description = "Organization administrators"
  privacy     = "closed"

  lifecycle {
    prevent_destroy = true
  }
}

resource "github_team" "contributors" {
  name        = "contributors"
  description = "Active contributors; no repository write access"
  privacy     = "closed"

  lifecycle {
    prevent_destroy = true
  }
}

# Both users are already organization owners. GitHub requires owners
# belonging to a team to be team maintainers, not ordinary members.
# This does not grant new organization-level privileges.
locals {
  administrator_logins = toset([
    "JamBalaya56562",
    "Not-Dhananjay-Mishra",
  ])
}

resource "github_team_membership" "administrators" {
  for_each = local.administrator_logins
  team_id  = github_team.administrators.id
  username = each.key
  role     = "maintainer"

  lifecycle {
    prevent_destroy = true
  }
}

# No github_team_repository grants for either team. Existing owners
# already have their organization permissions; contributors inherit only
# the organizational read baseline unless separately granted access.
# Contributor membership is intentionally left to the maintainers for now.
