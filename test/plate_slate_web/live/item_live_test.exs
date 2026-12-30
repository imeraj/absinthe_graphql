defmodule PlateSlateWeb.ItemLiveTest do
  use PlateSlateWeb.ConnCase, async: true

  import Phoenix.LiveViewTest
  import PlateSlate.Fixtures

  test "redirects unauthenticated visitors to login", %{conn: conn} do
    assert {:error, {:redirect, %{to: "/admin/session/new", flash: _}}} =
             live(conn, "/admin/items")
  end

  test "renders menu items and filters them through GraphQL", %{conn: conn} do
    PlateSlate.Seeds.run()
    employee = create_user(%{role: "employee"})
    conn = init_test_session(conn, employee_id: employee.id)

    {:ok, view, html} = live(conn, "/admin/items")

    assert html =~ "Listing Items"
    assert html =~ "Bánh mì"
    assert html =~ "Sandwiches"
    assert html =~ "Logout"

    html =
      view
      |> element("#item-filter")
      |> render_change(%{"filter" => %{"name" => "reuben", "order" => "ASC"}})

    assert html =~ "Reuben"
    refute html =~ "Bánh mì"
  end
end
