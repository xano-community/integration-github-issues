# GitHub Integration for Xano

Create issues and configure webhooks on GitHub repositories from your Xano backend.

## Functions

| Function | Description |
| --- | --- |
| `github_create_issue` | Creates a new issue in a GitHub repository. |
| `github_create_webhook` | Creates a webhook on a GitHub repository to receive event notifications. |

## Install

### Option A — Ask Claude Code

With the [Xano MCP](https://github.com/xano-labs/mcp-server) enabled in Claude Code, paste this into Claude:

> Install the integration at https://github.com/xano-community/integration-github-issues into my Xano workspace.

Claude will clone the repo and push the functions to your workspace.

### Option B — Use the Xano CLI

1. Install and authenticate the [Xano CLI](https://docs.xano.com/cli):
   ```sh
   npm install -g @xano/cli
   xano auth
   ```

2. Clone and push this integration:
   ```sh
   git clone https://github.com/xano-community/integration-github-issues.git
   cd integration-github-issues
   xano workspace:push . -w <your-workspace-id>
   ```

   Replace `<your-workspace-id>` with the ID from `xano workspace:list`.

## Configure Credentials

1. Log in to your GitHub account at https://github.com
2. Go to Settings > Developer settings > Personal access tokens > Fine-grained tokens
3. Click Generate new token
4. Select the repositories you want to access and grant Issues (read/write) and Webhooks (read/write) permissions
5. Copy the generated token
6. In Xano, set the environment variable GITHUB_TOKEN to your personal access token

Environment variables used by this integration:

- `GITHUB_TOKEN`

See `.env.example` for a template.

## Usage

Call any function from another function, task, or API endpoint using `function.run`:

```xs
function.run "github_create_issue" {
  input = {
    // See function signature for required parameters
  }
} as $result
```

## Function Reference

### `github_create_issue`

Opens a new issue in a specified GitHub repository with a title, body, and optional labels and assignees. Requires the repository owner and name. Useful for automating bug reports from user feedback forms, creating tasks from internal workflows, or syncing issues from external project management tools into GitHub.

### `github_create_webhook`

Registers a new webhook on a GitHub repository that sends HTTP POST requests to your specified URL when selected events occur. Configure which events to listen for, such as pushes, pull requests, or issues. Supports setting a secret for payload verification. Ideal for triggering Xano workflows in response to repository activity like new commits or pull request reviews.

## License

MIT — see [LICENSE](./LICENSE).
