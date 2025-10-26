defmodule HeadsUpWeb.Api.IncidentJSON do
  def index(%{incidents: incidents}), do: %{incidents: incidents |> Enum.map(&data/1)}

  def show(%{incident: incident}), do: %{incident: data(incident)}

  def error(%{changeset: changeset}) do
    %{errors: Ecto.Changeset.traverse_errors(changeset, fn {msg, _opts} -> msg end)}
  end

  defp data(incident) do
    %{
      id: incident.id,
      name: incident.name,
      description: incident.description,
      priority: incident.priority,
      status: incident.status,
      image_path: incident.image_path,
      category_id: incident.category_id
    }
  end
end
