# jido_connect_google_slides usage rules

## Integration

Use `Jido.Connect.actions(Jido.Connect.Google.Slides)` to list the actions.
Check the selected action and its required scopes before you call it.
Use the Connect runtime so that the host can enforce its policy.

## Credentials and tests

Keep credentials in the host. Do not put tokens in action input, logs, or
test fixtures. Use a fake transport for tests. Run `mix test` from
`apps/jido_connect_google_slides` in the Connect repository.
