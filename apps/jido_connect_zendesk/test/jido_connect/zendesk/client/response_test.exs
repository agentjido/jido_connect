defmodule Jido.Connect.Zendesk.Client.ResponseTest do
  use ExUnit.Case, async: true

  alias Jido.Connect.Zendesk.Client.Response

  describe "handle_ticket_response/1" do
    test "normalizes a single ticket response" do
      resp =
        {:ok,
         %{
           status: 200,
           body: %{
             "ticket" => %{
               "id" => 12_345,
               "subject" => "Cannot reset password",
               "status" => "open",
               "priority" => "normal",
               "type" => "incident",
               "tags" => ["password"],
               "created_at" => "2026-03-15T10:30:00Z",
               "updated_at" => "2026-05-10T14:22:00Z"
             }
           }
         }}

      assert {:ok, ticket} = Response.handle_ticket_response(resp)
      assert ticket.id == 12_345
      assert ticket.subject == "Cannot reset password"
      assert ticket.status == "open"
      assert ticket.tags == ["password"]
    end

    test "returns error for missing ticket key" do
      resp =
        {:ok,
         %{
           status: 200,
           body: %{"error" => "RecordNotFound"}
         }}

      assert {:error, _} = Response.handle_ticket_response(resp)
    end

    test "returns error for 404 status" do
      resp =
        {:ok,
         %{
           status: 404,
           body: %{"error" => "RecordNotFound", "description" => "Not found"}
         }}

      assert {:error, error} = Response.handle_ticket_response(resp)
      assert error.status == 404
    end
  end

  describe "handle_list_response/2" do
    test "handles list with items and pagination" do
      resp =
        {:ok,
         %{
           status: 200,
           body: %{
             "tickets" => [
               %{"id" => 1, "subject" => "First"},
               %{"id" => 2, "subject" => "Second"}
             ],
             "next_page" => "https://example.zendesk.com/api/v2/tickets.json?page=2",
             "previous_page" => nil,
             "count" => 42
           }
         }}

      assert {:ok, result} = Response.handle_list_response(resp, "tickets")
      assert length(result.items) == 2
      assert result.next_page =~ "page=2"
      assert result.count == 42
    end

    test "returns error for missing list key" do
      resp =
        {:ok,
         %{
           status: 200,
           body: %{"something_else" => []}
         }}

      assert {:error, _} = Response.handle_list_response(resp, "tickets")
    end

    test "returns error for 401 unauthorized" do
      resp =
        {:ok,
         %{
           status: 401,
           body: %{"error" => "Unauthorized", "description" => "Invalid credentials"}
         }}

      assert {:error, error} = Response.handle_list_response(resp, "tickets")
      assert error.status == 401
    end

    test "returns error for 429 rate limited" do
      resp =
        {:ok,
         %{
           status: 429,
           body: %{"error" => "Rate limited", "description" => "Too many requests"}
         }}

      assert {:error, error} = Response.handle_list_response(resp, "tickets")
      assert error.status == 429
    end
  end

  describe "handle_search_response/2" do
    test "handles search results with items" do
      resp =
        {:ok,
         %{
           status: 200,
           body: %{
             "results" => [
               %{"id" => 1, "subject" => "Search result 1"}
             ],
             "next_page" => nil,
             "count" => 1
           }
         }}

      assert {:ok, result} = Response.handle_search_response(resp, "results")
      assert length(result.items) == 1
      assert result.count == 1
    end

    test "returns error for invalid search response" do
      resp =
        {:ok,
         %{
           status: 200,
           body: %{"no_results_key" => []}
         }}

      assert {:error, _} = Response.handle_search_response(resp, "results")
    end

    test "returns error for provider error response" do
      resp =
        {:ok,
         %{
           status: 500,
           body: %{"error" => "InternalServerError"}
         }}

      assert {:error, error} = Response.handle_search_response(resp, "results")
      assert error.status == 500
    end
  end

  describe "handle_map_response/1" do
    test "returns map body on success" do
      resp = {:ok, %{status: 200, body: %{"key" => "value"}}}
      assert {:ok, %{"key" => "value"}} = Response.handle_map_response(resp)
    end

    test "returns error for non-map body on success status" do
      resp = {:ok, %{status: 200, body: "not a map"}}
      assert {:error, _} = Response.handle_map_response(resp)
    end
  end

  describe "handle_ticket_write_response/1" do
    test "normalizes a created ticket response" do
      resp =
        {:ok,
         %{
           status: 201,
           body: %{
             "ticket" => %{
               "id" => 99_001,
               "subject" => "Login issue",
               "status" => "new",
               "priority" => "normal",
               "type" => "incident",
               "tags" => ["urgent"],
               "created_at" => "2026-05-19T10:00:00Z",
               "updated_at" => "2026-05-19T10:00:00Z"
             }
           }
         }}

      assert {:ok, ticket} = Response.handle_ticket_write_response(resp)
      assert ticket.id == 99_001
      assert ticket.subject == "Login issue"
      assert ticket.status == "new"
      assert ticket.tags == ["urgent"]
    end

    test "returns error for missing ticket key" do
      resp = {:ok, %{status: 200, body: %{"error" => "InvalidAttribute"}}}
      assert {:error, _} = Response.handle_ticket_write_response(resp)
    end

    test "returns error for 422 validation failure" do
      resp =
        {:ok,
         %{
           status: 422,
           body: %{"error" => "InvalidAttribute", "description" => "Subject is required"}
         }}

      assert {:error, error} = Response.handle_ticket_write_response(resp)
      assert error.status == 422
    end

    test "returns error for 401 unauthorized" do
      resp =
        {:ok,
         %{
           status: 401,
           body: %{"error" => "Unauthorized"}
         }}

      assert {:error, error} = Response.handle_ticket_write_response(resp)
      assert error.status == 401
    end
  end

  describe "handle_comment_write_response/1" do
    test "extracts comment from audit events" do
      resp =
        {:ok,
         %{
           status: 200,
           body: %{
             "audit" => %{
               "ticket_id" => 12_345,
               "events" => [
                 %{
                   "type" => "Comment",
                   "id" => 60_001,
                   "body" => "Looking into this.",
                   "public" => true,
                   "author_id" => 9001,
                   "created_at" => "2026-05-19T12:30:00Z"
                 }
               ]
             }
           }
         }}

      assert {:ok, comment} = Response.handle_comment_write_response(resp)
      assert comment.id == 60_001
      assert comment.body == "Looking into this."
      assert comment.public == true
      assert comment.author_id == 9001
      assert comment.ticket_id == 12_345
    end

    test "extracts private comment from audit events" do
      resp =
        {:ok,
         %{
           status: 200,
           body: %{
             "audit" => %{
               "ticket_id" => 12_345,
               "events" => [
                 %{
                   "type" => "Comment",
                   "id" => 60_002,
                   "body" => "Internal note.",
                   "public" => false,
                   "author_id" => 9001,
                   "created_at" => "2026-05-19T12:35:00Z"
                 }
               ]
             }
           }
         }}

      assert {:ok, comment} = Response.handle_comment_write_response(resp)
      assert comment.public == false
      assert comment.body == "Internal note."
    end

    test "returns error when no comment event in audit" do
      resp =
        {:ok,
         %{
           status: 200,
           body: %{
             "audit" => %{
               "ticket_id" => 12_345,
               "events" => [
                 %{"type" => "Change", "value" => "solved"}
               ]
             }
           }
         }}

      assert {:error, _} = Response.handle_comment_write_response(resp)
    end

    test "returns error for 404 ticket not found" do
      resp =
        {:ok,
         %{
           status: 404,
           body: %{"error" => "RecordNotFound"}
         }}

      assert {:error, error} = Response.handle_comment_write_response(resp)
      assert error.status == 404
    end

    test "returns error for non-map body" do
      resp = {:ok, %{status: 200, body: "not a map"}}
      assert {:error, _} = Response.handle_comment_write_response(resp)
    end
  end
end
