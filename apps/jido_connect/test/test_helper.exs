# Umbrella tests check every provider app. They run from the umbrella root,
# where Mix loads those apps, and are excluded when this app runs alone.
umbrella? = List.keymember?(Application.loaded_applications(), :jido_connect_github, 0)
ExUnit.start(exclude: if(umbrella?, do: [:live_smoke], else: [:live_smoke, :umbrella]))
Code.require_file("support/catalog_fixtures.ex", __DIR__)
Code.require_file("support/runtime_fixtures.ex", __DIR__)
Code.require_file("support/live_smoke.ex", __DIR__)
