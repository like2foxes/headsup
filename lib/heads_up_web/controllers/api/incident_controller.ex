defmodule HeadsUpWeb.Api.IncidentController do
  alias HeadsUp.Incidents
  alias HeadsUp.Admin
  use HeadsUpWeb, :controller

  def index(conn, _params) do
    incidents = Incidents.list_incidents()

    render(conn, :index, incidents: incidents)
  end

  def show(conn, %{"id" => id}) do
    incident = Incidents.get_incident!(id)
    render(conn, :show, incident: incident)
  end

  def create(conn, %{"incident" => incident_params}) do
    case Admin.create_incident(incident_params) do
      {:ok, incident} ->
        conn
        |> put_status(:created)
        |> put_resp_header("location", ~p"/api/incidents/%{incident}")
        |> render(:show, incident: incident)

      {:error, changeset} ->
        conn
        |> put_status(:unprocessable_entity)
        |> render(:error, changeset: changeset)
    end
  end
end
