# Adopt the existing organization settings and teams; never create a
# replacement organization or team on the first apply.
import {
  to = github_organization_settings.this
  id = "373457130"
}

import {
  to = github_actions_organization_permissions.this
  id = "gh-api-oss"
}

import {
  to = github_actions_organization_workflow_permissions.this
  id = "gh-api-oss"
}

import {
  to = github_team.administrators
  id = "21354317"
}

import {
  to = github_team.contributors
  id = "21354318"
}

import {
  for_each = local.administrator_logins
  to       = github_team_membership.administrators[each.key]
  id       = "21354317:${each.key}"
}
