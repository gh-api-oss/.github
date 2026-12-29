# Read GITHUB_TOKEN from the owner-controlled process environment.
# The organization is fixed; this module must never target another org.
provider "github" {
  owner = "gh-api-oss"
}
