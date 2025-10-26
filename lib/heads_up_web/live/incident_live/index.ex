defmodule HeadsUpWeb.IncidentLive.Index do
  alias HeadsUp.Incidents
  alias HeadsUp.Categories
  use HeadsUpWeb, :live_view
  import HeadsUpWeb.CustomComponents

  def mount(_params, _session, socket) do
    socket = assign(socket, category_options: Categories.category_names_and_slugs())
    {:ok, socket}
  end

  def handle_params(params, _uri, socket) do
    socket =
      socket
      |> stream(:incidents, Incidents.filter_incidents(params), reset: true)
      |> assign(:form, to_form(params))

    {:noreply, socket}
  end

  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div class="incident-index">
        <.headline>
          <.icon name="hero-trophy-mini" /> 25 Incidents Resolved This Month!
          <:tagline :let={vibe}>
            Thanks for pitching in. {vibe}
          </:tagline>
          <:tagline :let={vibe}>
            Don't forget to come for Champions League today {vibe}
          </:tagline>
        </.headline>
        <.filter_form form={@form} category_options={@category_options} />
        <div class="incidents" id="incidents" phx-update="stream">
          <.card :for={{dom_id, incident} <- @streams.incidents} incident={incident} id={dom_id} />
        </div>
      </div>
    </Layouts.app>
    """
  end

  def filter_form(assigns) do
    ~H"""
    <.form for={@form} id="filter_form" phx-change="filter">
      <.input
        phx-debounce="500"
        field={@form[:q]}
        placeholder="search..."
        autocomplete="off"
      />
      <.input
        type="select"
        prompt="Status"
        field={@form[:status]}
        options={[:pending, :resolved, :canceled]}
      />
      <.input
        type="select"
        prompt="Category"
        field={@form[:category]}
        options={@category_options}
      />
      <.input
        type="select"
        prompt="Sort by"
        field={@form[:sort_by]}
        options={[
          Name: "name",
          "Priority: Low to High": "priority_asc",
          "Priority: High to Low": "priority_desc",
          Category: "category"
        ]}
      />
      <.link patch={~p"/incidents"}>Reset</.link>
    </.form>
    """
  end

  def handle_event("filter", params, socket) do
    params =
      params
      |> Map.take(["status", "q", "sort_by", "category"])
      |> Map.reject(fn {_, v} -> v == "" end)

    socket = push_patch(socket, to: ~p"/incidents?#{params}")

    {:noreply, socket}
  end
end
