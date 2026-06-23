function "github_create_webhook" {
  description = "Create a webhook for repository events"
  input {
    text owner { description = "Repository owner (user or organization)" }
    text repo { description = "Repository name" }
    text url { description = "Payload delivery URL (must be HTTPS)" }
    json events? { description = "Array of event names to subscribe to (e.g. push, pull_request, issues). Defaults to push" }
    text content_type?="json" { description = "Payload content type: json or form" }
    text secret? { description = "Secret for webhook signature verification" }
    bool active?=true { description = "Whether the webhook is active" }
  }
  stack {
    var $config {
      value = {
        url: $input.url,
        content_type: $input.content_type
      }
    }
    var.update $config { value = $config|set_ifnotempty:"secret":$input.secret }

    var $events { value = $input.events ?? ["push"] }

    var $params {
      value = {
        name: "web",
        active: $input.active,
        events: $events,
        config: $config
      }
    }

    api.request {
      url = "https://api.github.com/repos/" ~ $input.owner ~ "/" ~ $input.repo ~ "/hooks"
      method = "POST"
      headers = ["Authorization: Bearer " ~ $env.GITHUB_TOKEN, "Accept: application/vnd.github+json", "Content-Type: application/json"]
      params = $params
      mock = {
        "creates webhook successfully": { response: { status: 201, result: { id: 987654, type: "Repository", name: "web", active: true, events: ["push"], config: { url: "https://example.com/webhook", content_type: "json" }, created_at: "2024-01-15T10:30:00Z" } } }
      }
    } as $api_result

    precondition ($api_result.response.status == 201) {
      error_type = "standard"
      error = "GitHub API error: " ~ ($api_result.response.result|json_encode)
    }

    var $result { value = $api_result.response.result }
  }
  response = $result

  test "creates webhook successfully" {
    input = { owner: "acme", repo: "app", url: "https://example.com/webhook" }
    expect.to_not_be_null ($response.id)
    expect.to_be_true ($response.active)
    expect.to_equal ($response.name) { value = "web" }
  }
}