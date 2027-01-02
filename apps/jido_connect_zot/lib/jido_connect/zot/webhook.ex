defmodule Jido.Connect.Zot.Webhook do
  @moduledoc """
  Pure helpers for native Zot HTTP CloudEvents.

  `verify_delivery/4` accepts `{:basic, username, password}` or `{:bearer, token}`
  receiver credentials, separate from the registry API key. Options `:source`
  and `:type_prefix` default to `"zotregistry.dev"` and `"zotregistry"`.
  Both binary and structured JSON CloudEvents 1.0 are accepted. Authentication
  verifies the sender credential, not a body signature; use HTTPS.

  Hosts bind ingress to a connection, store receiver credentials, and persist
  `delivery.metadata.dedupe_key` atomically before dispatching signals. Pass
  previously seen keys as `seen_delivery_ids:` to flag duplicates. No timestamp
  replay window is enforced: Zot uses static sink credentials and emits events
  asynchronously. Generated webhook sensors are metadata-only.

  Deliveries retain allowlisted fields, excluding raw manifests and all request
  headers. Unknown event types have no normalized signal.
  """
  alias Jido.Connect.Zot.Webhook.{Normalizer, Verification}
  defdelegate verify_delivery(body, headers, credentials, opts \\ []), to: Verification
  defdelegate authenticate(headers, credentials), to: Verification
  defdelegate normalize_signal(delivery), to: Normalizer
end
