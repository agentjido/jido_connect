# jido_connect_microsoft usage rules

## Integration

Use this library from the product connector. Keep endpoint selection and
operation scopes in that connector. Do not register this library as a provider.

## Credentials and tests

Keep credentials in the host. Do not put tokens in action input, logs, or
test fixtures. Use a fake transport for tests. Run `mix test` from
`apps/jido_connect_microsoft` in the Connect repository.
