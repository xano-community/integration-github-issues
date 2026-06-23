function "github_create_issue" {
  description = "Create a new issue in a GitHub repository"
  input {
    text owner { description = "Repository owner (user or organization)" }
    text repo { description = "Repository name" }
    text title { description = "Issue title" }
    text body? { description = "Issue body content (Markdown supported)" }
    json labels? { description = "Array of label names to apply" }
    json assignees? { description = "Array of GitHub usernames to assign" }
  }
  stack {
    var $params {
      value = {
        title: $input.title
      }
    }
    var.update $params { value = $params|set_ifnotempty:"body":$input.body }
    var.update $params { value = $params|set_ifnotempty:"labels":$input.labels }
    var.update $params { value = $params|set_ifnotempty:"assignees":$input.assignees }

    api.request {
      url = "https://api.github.com/repos/" ~ $input.owner ~ "/" ~ $input.repo ~ "/issues"
      method = "POST"
      headers = ["Authorization: Bearer " ~ $env.GITHUB_TOKEN, "Accept: application/vnd.github+json", "Content-Type: application/json"]
      params = $params
      mock = {
        "creates issue successfully": { response: { status: 201, result: { id: 123456789, number: 42, title: "Bug: login fails", state: "open", html_url: "https://github.com/acme/app/issues/42", user: { login: "octocat" }, created_at: "2024-01-15T10:30:00Z" } } }
      }
    } as $api_result

    precondition ($api_result.response.status == 201) {
      error_type = "standard"
      error = "GitHub API error: " ~ ($api_result.response.result|json_encode)
    }

    var $result { value = $api_result.response.result }
  }
  response = $result

  test "creates issue successfully" {
    input = { owner: "acme", repo: "app", title: "Bug: login fails", body: "Steps to reproduce..." }
    expect.to_equal ($response.number) { value = 42 }
    expect.to_equal ($response.state) { value = "open" }
    expect.to_not_be_null ($response.html_url)
  }
}