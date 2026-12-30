defmodule PlateSlateWeb.AdminAuth do
  @moduledoc false

  import Phoenix.LiveView

  def on_mount(:ensure_employee, _params, session, socket) do
    with id when not is_nil(id) <- session["employee_id"],
         %{} = user <- PlateSlate.Accounts.lookup("employee", id) do
      {:cont, assign(socket, :current_user, user)}
    else
      _ ->
        {:halt,
         socket
         |> put_flash(:error, "Please log in to continue")
         |> redirect(to: "/admin/session/new")}
    end
  end
end
