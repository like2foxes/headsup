defmodule HeadsUpWeb.AdminIncidentLive.Form do
  use HeadsUpWeb, :live_view

  alias HeadsUp.Incidents.Incident
  alias HeadsUp.Admin
  alias HeadsUp.Categories

  @impl true
  def mount(params, _session, socket) do
    socket =
      socket
      |> assign(:category_options, Categories.category_names_and_ids())
      |> apply_action(socket.assigns.live_action, params)

    {:ok, socket}
  end

  defp apply_action(socket, :new, _params) do
    incident = %Incident{}
    changeset = Admin.change_incident(incident)

    socket
    |> assign(:page_title, "New Incident")
    |> assign(:form, to_form(changeset))
    |> assign(:incident, incident)
  end

  defp apply_action(socket, :edit, %{"id" => id}) do
    incident = Admin.get_incident!(id)
    changeset = Admin.change_incident(incident)

    socket
    |> assign(:page_title, "Edit Incident")
    |> assign(:form, to_form(changeset))
    |> assign(:incident, incident)
  end

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div class="p-12">
        <.header>
          {@page_title}
        </.header>
        <.form for={@form} phx-submit="save" phx-change="validate" id="incident-form" class="mb-4">
          <.input label="Name" field={@form[:name]} placeholder="Name..." required />
          <.input
            label="Description"
            type="textarea"
            field={@form[:description]}
            placeholder="Description..."
            phx-debounce="blur"
          />
          <.input label="Priority" type="number" field={@form[:priority]} />
          <.input
            label="Status"
            prompt="Choose a status"
            type="select"
            field={@form[:status]}
            options={[:pending, :resolved, :canceled]}
          />
          <.input
            label="Category"
            prompt="Choose a Category"
            type="select"
            field={@form[:category_id]}
            options={@category_options}
          />
          <.input
            label="Image Path"
            type="text"
            field={@form[:image_path]}
            placeholder="Image path..."
          />
          <.button phx-disable-with="Saving..." class="btn btn-primary">Save Incident</.button>
        </.form>
        <.link navigate={~p"/admin/incidents"}><.icon name="hero-arrow-left" />Back</.link>
      </div>
    </Layouts.app>
    """
  end

  @impl true
  def handle_event("validate", %{"incident" => incident_params}, socket) do
    changeset = Admin.change_incident(%Incident{}, incident_params)
    socket = assign(socket, :form, to_form(changeset, action: :validate))
    {:noreply, socket}
  end

  @impl true
  def handle_event("save", %{"incident" => incident_params}, socket) do
    save_incident(socket, socket.assigns.live_action, incident_params)
  end

  defp save_incident(socket, :new, incident_params) do
    case Admin.create_incident(incident_params) do
      {:ok, _incident} ->
        socket =
          socket
          |> put_flash(:info, "Incident was created successfully")
          |> push_navigate(to: ~p"/admin/incidents")

        {:noreply, socket}

      {:error, %Ecto.Changeset{} = changeset} ->
        socket = assign(socket, :form, to_form(changeset))
        {:noreply, socket}
    end
  end

  defp save_incident(socket, :edit, incident_params) do
    case Admin.update_incident(socket.assigns.incident, incident_params) do
      {:ok, _incident} ->
        socket =
          socket
          |> put_flash(:info, "Incident was edited successfully")
          |> push_navigate(to: ~p"/admin/incidents")

        {:noreply, socket}

      {:error, %Ecto.Changeset{} = changeset} ->
        socket = assign(socket, :form, to_form(changeset))
        {:noreply, socket}
    end
  end
end
