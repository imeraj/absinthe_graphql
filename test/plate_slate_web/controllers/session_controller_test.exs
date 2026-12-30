defmodule PlateSlateWeb.SessionControllerTest do
  use PlateSlateWeb.ConnCase, async: true

  import PlateSlate.Fixtures

  test "GET /admin/session/new renders login form", %{conn: conn} do
    conn = get(conn, "/admin/session/new")

    html = html_response(conn, 200)
    assert html =~ "Login"
    assert html =~ "password"
  end

  test "POST /admin/session logs in with valid credentials and DELETE logs out", %{conn: conn} do
    PlateSlate.Seeds.run()
    employee = create_user(%{role: "employee"})

    conn =
      post(conn, "/admin/session", %{"email" => employee.email, "password" => "super-secret"})

    assert redirected_to(conn) == "/admin/items"
    assert get_session(conn, :employee_id) == employee.id

    conn = get(conn, "/admin/items")
    assert html_response(conn, 200) =~ "Bánh mì"

    conn = delete(conn, "/admin/session")
    assert redirected_to(conn) == "/admin/session/new"
    refute get_session(conn, :employee_id)
  end

  test "POST /admin/session renders login with error on invalid credentials", %{conn: conn} do
    employee = create_user(%{role: "employee"})

    conn =
      post(conn, "/admin/session", %{"email" => employee.email, "password" => "wrong-password"})

    html = html_response(conn, 200)
    assert html =~ "Login"
  end
end
