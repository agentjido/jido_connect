defmodule Jido.Connect.Slack.UserActionsTest do
  use ExUnit.Case, async: true

  import Jido.Connect.Slack.TestSupport.ActionRuntime

  alias Jido.Connect
  alias Jido.Connect.Slack.Actions

  test "generated auth test action delegates through integration runtime" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              team_id: "T123",
              team: "Demo",
              user_id: "U123",
              user: "demo-user",
              bot_id: "B123",
              enterprise_id: "E123",
              is_enterprise_install: true
            }} =
             Actions.AuthTest.run(
               %{},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "generated list users action delegates through integration runtime" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              users: [
                %{
                  id: "U123",
                  team_id: "T123",
                  name: "ada",
                  real_name: "Ada Lovelace",
                  profile: %{"email" => "ada@example.com"}
                }
              ],
              next_cursor: "next"
            }} =
             Actions.ListUsers.run(
               %{limit: 100},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "generated user info action distinguishes user and bot profiles" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              user_id: "U123",
              team_id: "T123",
              name: "ada",
              real_name: "Ada Lovelace",
              is_bot: false,
              is_app_user: false,
              user_type: "user",
              profile: %{
                email: "ada@example.com",
                display_name: "ada",
                real_name: "Ada Lovelace"
              },
              user: %{id: "U123"}
            }} =
             Actions.UserInfo.run(
               %{user: "U123"},
               %{integration_context: context, credential_lease: lease}
             )

    assert {:ok,
            %{
              user_id: "B123",
              name: "build-bot",
              is_bot: true,
              user_type: "bot",
              bot_id: "B999",
              profile: %{bot_id: "B999", display_name: "build-bot"}
            }} =
             Actions.UserInfo.run(
               %{user: "B123"},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "generated lookup user by email action delegates through integration runtime" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              user_id: "U123",
              team_id: "T123",
              name: "ada",
              real_name: "Ada Lovelace",
              user_type: "user",
              profile: %{
                email: "ada@example.com",
                display_name: "ada",
                real_name: "Ada Lovelace"
              },
              user: %{id: "U123"}
            }} =
             Actions.LookupUserByEmail.run(
               %{email: "ada@example.com"},
               %{integration_context: context, credential_lease: lease}
             )

    assert {:ok, %{user_id: "UAPP", user_type: "app_user"} = app_user} =
             Actions.LookupUserByEmail.run(
               %{email: "app@example.com"},
               %{integration_context: context, credential_lease: lease}
             )

    refute Map.has_key?(app_user, :profile)

    assert {:ok, %{user_id: "B123", user_type: "bot"} = bot_user} =
             Actions.LookupUserByEmail.run(
               %{email: "bot@example.com"},
               %{integration_context: context, credential_lease: lease}
             )

    refute Map.has_key?(bot_user, :profile)
  end

  test "lookup user by email returns config errors from missing client" do
    {context, lease} = context_and_lease()

    lease = %{lease | fields: %{access_token: "token"}}

    assert {:error,
            %Connect.Error.ConfigError{
              key: :slack_client,
              message: "Slack client module is required"
            }} =
             Actions.LookupUserByEmail.run(
               %{email: "ada@example.com"},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "lookup user by email requires Slack email scope" do
    {context, lease} = context_and_lease()

    context = %{
      context
      | connection: %{
          context.connection
          | scopes: ["channels:read", "chat:write", "team:read", "users:read"]
        }
    }

    assert {:error,
            %Connect.Error.AuthError{
              reason: :missing_scopes,
              missing_scopes: ["users:read.email"]
            }} =
             Actions.LookupUserByEmail.run(
               %{email: "ada@example.com"},
               %{integration_context: context, credential_lease: lease}
             )
  end

  test "generated team info action delegates through integration runtime" do
    {context, lease} = context_and_lease()

    assert {:ok,
            %{
              team_id: "T123",
              name: "Demo",
              domain: "demo",
              email_domain: "demo.example",
              enterprise_id: "E123",
              enterprise_name: "Example Enterprise",
              team: %{"id" => "T123"}
            }} =
             Actions.TeamInfo.run(
               %{team_id: "T123"},
               %{integration_context: context, credential_lease: lease}
             )
  end
end
