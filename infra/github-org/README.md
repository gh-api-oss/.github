# Organization settings as code

This module adopts the live `gh-api-oss` organization. It follows the
separation of organization-level infrastructure from repository-level
configuration. The initial configuration adopts existing resources and
restricts non-owner repository and Pages creation. Paid security features
remain unchanged.

## Managed resources

- Organization settings: default repository access, repository and Pages creation,
  Projects and sign-off.
- GitHub Actions: enabled repositories, allowed actions, SHA pinning policy,
  and default read-only workflow token with PR approval disabled.
- Administrators and contributors teams. Existing administrators are team
  maintainers, listed directly in `teams.tf`. The contributors team has no explicit repository access grants
  or managed invitations. Organization owners retain their existing access.

## Contributor access

Organization owners retain full administration, including repository creation.
Regular members of the contributors team inherit read-only repository access
and receive no write, maintain, admin, or organization-level roles. Members
cannot create organization repositories or Pages sites. Public contributions
use pull requests from personal forks; individual and team grants must not
override this read-only baseline.

Before inviting contributors, owners must also restrict team creation to
owners in the organization Member privileges settings. The current GitHub
provider and documented organization update API do not expose that setting.
Review existing direct and team grants and project permissions separately:
repository access alone does not prevent organization members from creating
projects. If projects must be unavailable to members entirely, assess the
organization-wide Projects setting, which also affects owners. Do not
grant elevated project roles to contributors.

Organization owner roles, invitations, member visibility, team repository
grants, individual repository settings and rulesets, Actions event policies,
2FA, billing and legacy new-repository security enablement defaults are not changed by this initial module. Security configurations will be managed separately. The org's existing
2FA requirement remains in place. Billing/contact and profile fields are
ignored in this baseline; the organization profile README lives in
`profile/README.md`.

## Validate

With the latest OpenTofu release (at least 1.13), from this directory:

```sh
tofu fmt -check -recursive
tofu init -backend=false -input=false -lockfile=readonly
tofu validate
```

For validation only, set `TF_VAR_state_passphrase` to a synthetic
64-character lowercase hex value. The PR CI runs these checks only with
a synthetic value, no organization token, no import/plan/apply and no
state artifact.

## Bootstrap (owner only, after review)

Set environment variables privately using a secure local secret manager:

- `GITHUB_TOKEN`: an organization-owner token with appropriate organization
  administration/read permissions. Do not use this token in fork PRs.
- `TF_VAR_state_passphrase`: a unique persistent 64-character lowercase hex
  value generated from 32 random bytes. Store it separately from the state;
  never reuse the CI dummy value.

Use a fresh local checkout of trusted reviewed code. No workflow applies
changes automatically on merge. The import blocks adopt already existing
resources. Run:

```sh
tofu init -input=false -lockfile=readonly
tofu plan -input=false -out=bootstrap.tfplan
```

Inspect the plan in private because imports may expose member logins and
existing billing settings even when inputs are marked sensitive. Do not
publish plan output, decrypted JSON, or state. The initial plan must show
**seven imports, zero additions, one in-place update of organization
settings, and zero deletions**. The only planned changes must be to disable
member creation of repositories and Pages. Stop if anything else changes.
After explicit owner approval, applying the reviewed plan records the
existing resources and enforces the reviewed restrictions. Subsequent plans must show no
changes unless a separately reviewed configuration change is intentional.

```sh
tofu apply bootstrap.tfplan
tofu plan -input=false -detailed-exitcode
```

This PR uses encrypted local state and encrypted saved plans with no
plaintext fallback. Both are ignored by Git. Keep an independently secured
backup of the state and never store the passphrase alongside it. Only one
owner should operate on this local state; move to an agreed shared encrypted
backend and serialized trusted CI before adding multi-owner or automated
apply. Prefer an organization-owned private GitHub App with workload
federation (OIDC) for a trusted main-only workflow and a protected
environment for owner-approved changes; use short-lived installation
tokens instead of a stored personal access token. Verify all required
API permissions with a read-only plan before enabling writes. See the
[GitHub workload federation documentation](https://docs.github.com/en/actions/how-tos/secure-your-work/security-harden-deployments/workload-federation-in-github-apps).
Never start from a fresh empty state to replace an existing state.
Do not use `tofu destroy`: removing these resource declarations can change
organization settings or remove teams. The lifecycle protections add a guard.

For provider updates, Dependabot uses the OpenTofu ecosystem. For manual
updates, regenerate the lock file with `tofu init -backend=false -upgrade`
and `tofu providers lock`; retain the supported-platform checksums and review
the lock diff. Never commit the local provider cache or state.
