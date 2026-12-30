defmodule PlateSlateWeb.ItemController do
  use PlateSlateWeb, :controller

  use Absinthe.Phoenix.Controller, schema: PlateSlateWeb.Schema, action: [mode: :internal]

  @graphql """
  query Index {
    menu_items(first: 100) {
      edges {
        node {
          name
          category {
            name
          }
        }
      }
    }
  }
  """
  def index(conn, %{data: %{menu_items: %{edges: edges}}}) do
    render(conn, "index.html", items: Enum.map(edges, & &1.node))
  end
end
