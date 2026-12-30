defmodule PlateSlateWeb.ItemLive do
  use PlateSlateWeb, :live_view

  alias PlateSlateWeb.Schema

  @menu_items_query """
  query Items($first: Int, $filter: MenuItemFilter, $order: SortOrder) {
    menu_items(first: $first, filter: $filter, order: $order) {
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

  @impl true
  def mount(_params, _session, socket) do
    {:ok, load_items(assign(socket, page_title: "Listing Items", name_filter: "", order: "ASC"))}
  end

  @impl true
  def handle_event("filter", %{"filter" => params}, socket) do
    name_filter = Map.get(params, "name", "")
    order = Map.get(params, "order", "ASC")

    {:noreply,
     socket
     |> assign(name_filter: name_filter, order: order)
     |> load_items()}
  end

  defp load_items(socket) do
    variables =
      %{
        "first" => 100,
        "filter" =>
          if(socket.assigns.name_filter == "",
            do: nil,
            else: %{"name" => socket.assigns.name_filter}
          ),
        "order" => socket.assigns.order
      }
      |> Enum.reject(fn {_, value} -> is_nil(value) end)
      |> Map.new()

    case Absinthe.run(@menu_items_query, Schema,
           variables: variables,
           context: %{current_user: socket.assigns.current_user}
         ) do
      {:ok, %{data: %{"menu_items" => %{"edges" => edges}}}} ->
        assign(socket, items: Enum.map(edges, & &1["node"]))

      {:ok, %{errors: errors}} ->
        message =
          errors
          |> Enum.map(&(Map.get(&1, "message") || Map.get(&1, :message) || inspect(&1)))
          |> Enum.join(", ")

        socket
        |> put_flash(:error, "GraphQL error: #{message}")
        |> assign(items: [])
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <h1>Listing Items</h1>

    <%= form_for :filter, "#",
      [
        id: "item-filter",
        method: "get",
        phx_change: "filter",
        phx_submit: "filter"
      ], fn f -> %>
      <div class="form-group">
        <label>
          Name: <%= text_input f, :name, value: @name_filter, placeholder: "Filter by name" %>
        </label>
        <label>
          Order:
          <%= select f, :order, [{"Ascending", "ASC"}, {"Descending", "DESC"}], value: @order %>
        </label>
      </div>
    <% end %>

    <table>
      <thead>
        <tr>
          <th>Menu Items</th>
          <th>Category</th>
        </tr>
      </thead>
      <tbody>
        <%= for item <- @items do %>
          <tr>
            <td><%= item["name"] %></td>
            <td><%= get_in(item, ["category", "name"]) %></td>
          </tr>
        <% end %>
      </tbody>
    </table>
    """
  end
end
