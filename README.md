# pinkha-app/.github

Organization-wide automation for pinkha-app.

## Project sync

`.github/workflows/sync-project.yml` runs every 15 minutes and on demand. It
puts every open issue and pull request of every repository on the
[Pinkha project](https://github.com/orgs/pinkha-app/projects/1). It also sets
their **Status**: Todo for an open issue, In Progress for an open pull
request, Done once closed or merged.

It needs one secret, `PROJECT_SYNC_TOKEN`: a fine-grained personal access
token, resource owner `pinkha-app`, with

- Organization permissions → **Projects: Read and write**
- Repository permissions (all repositories) → **Issues: Read**, **Pull requests: Read**, **Metadata: Read**

The default `GITHUB_TOKEN` cannot write to an organization project.
