defmodule HeadsUpWeb.IncidentLive.Show do
  use HeadsUpWeb, :live_view
  alias HeadsUp.Incidents
  import HeadsUpWeb.CustomComponents

  @impl true
  def mount(_params, _session, socket) do
    {:ok, socket}
  end

  @impl true
  def handle_params(%{"id" => id}, _uri, socket) do
    incident = Incidents.get_incident_with_category!(id)

    socket =
      socket
      |> assign(incident: incident)
      |> assign_async(:urgent_incidents, fn ->
        {:ok, %{urgent_incidents: Incidents.urgent_incidents(incident)}}
      end)

    {:noreply, socket}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div class="incident-show">
        <div class="incident">
          <img src={@incident.image_path} />
          <section>
            <div class="... text-lime-600 border-lime-600">
              {@incident.status}
            </div>
            <header>
              <div>
                <h2>{@incident.name}</h2>
                <h3>{@incident.category.name}</h3>
              </div>
              <div class="priority">
                {@incident.priority}
              </div>
            </header>
            <div class="description">
              {@incident.description}
            </div>
          </section>
        </div>
        <div class="activity">
          <div class="left"></div>
          <div class="right">
            <.urgent_incidents incidents={@urgent_incidents} />
          </div>
        </div>
      </div>
    </Layouts.app>
    """
  end
end
