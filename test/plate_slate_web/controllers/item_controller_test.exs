defmodule PlateSlateWeb.ItemControllerTest do
  use PlateSlateWeb.ConnCase, async: true

  import PlateSlate.Fixtures

  test "GET /admin/items renders menu items and categories", %{conn: conn} do
    PlateSlate.Seeds.run()
    employee = create_user(%{role: "employee"})
    conn = init_test_session(conn, employee_id: employee.id)

    conn = get(conn, "/admin/items")

    html = html_response(conn, 200)
    assert html =~ "Bánh mì"
    assert html =~ "Sandwiches"
  end

  test "GET /admin/items redirects unauthenticated requests", %{conn: conn} do
    conn = get(conn, "/admin/items")

    assert redirected_to(conn) == "/admin/session/new"
  end
end
