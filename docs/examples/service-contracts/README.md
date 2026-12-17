# Run the V3 service examples

These examples use local responses and synthetic accounts. They require
no provider credentials. The [agent guide](../../guides/agent-service-bindings.md)
explains the bindings and the [plan](../../plans/2026-12-17-service-contracts.md#current-system-and-measured-baseline)
records the baseline from 17 December 2026.

| Example | What to check |
| --- | --- |
| [Native Drive read](file_reader.exs) | A running agent returns `Notes.txt`. The reviewed AI pack exposes only `google_drive_file_get`. |
| [Two services per agent](paired_services.exs) | Two agent definitions use the same file and calendar signals. Expect four `PASS` lines. The four connectors are fixtures. |
| [Native read diagnostic](service_read_baseline.exs) | Compare runtime and catalog validation across the V3 actions. Then inspect five native agent turns and the three Microsoft output schemas. |

## Reproduce the recorded results

The documentation and the V3 application can be on different branches.
Start in the repository root that contains these scripts. Use Elixir
1.19.5 and Erlang/OTP 28.3 to match the recorded run. The commands extract
the [tested V3 commit](https://github.com/agentjido/jido_connect/tree/d69c98f0383655d4b6172efc9c231238d2f9e143)
to a temporary directory and leave your checkout unchanged. Dependency
setup can require network access.

```sh
(
  set -e
  examples="$PWD/docs/examples/service-contracts"
  revision=d69c98f0383655d4b6172efc9c231238d2f9e143
  git cat-file -e "$revision^{commit}"
  build=$(mktemp -d)
  echo "Temporary V3 build in $build"
  git archive "$revision" | tar -x -C "$build"
  cd "$build"
  export MIX_ENV=test
  mix deps.get --check-locked
  mix compile --warnings-as-errors
  mix run --no-compile "$examples/file_reader.exs"
  mix run --no-compile "$examples/paired_services.exs"
  mix run --no-compile "$examples/service_read_baseline.exs"
)
```

If Git cannot find the commit, fetch the history of `release/3.0` first.
Run each example in its own Mix process to isolate its application settings.
The temporary directory contains only the extracted source, dependencies
and build output. You can remove it after the checks.

## Interpret the diagnostic

A successful script exit means the diagnostic ran. Read the individual
turn statuses to see which actions succeeded.

- **Schema check.** The pinned catalog has 673 entries, including 592
  actions. Zoi accepted `{}` for 66 actions whose JSON Schema rejected it.
  The diagnostic removes optional fields with defaults from the required
  list in a temporary copy. The two validators then agree on `{}`.
  This comparison does not test nonempty inputs.
- **Native reads.** Drive and Google Calendar commit. OneDrive and
  SharePoint fail at `:item`. Microsoft Calendar fails at `:event`.
  All three handlers return structs where the action expects a map.
  The last three checks compare the original output with a top-level map.
  A passing map check leaves nested field validation and privacy to verify.
- **After a fix.** Run the scripts from the changed V3 checkout with
  `examples` pointing to this directory. Recompile that checkout. Expect
  all five native turns to commit and compare the original schemas before
  the in-memory change. Use the [acceptance checks](../../plans/2026-12-17-service-contracts.md#verification-contract)
  to verify the real provider adapters.
