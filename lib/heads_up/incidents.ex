defmodule HeadsUp.Incidents do
  alias HeadsUp.Incidents.Incident
  alias HeadsUp.Repo
  import Ecto.Query

  def list_incidents do
    Repo.all(Incident)
  end

  def get_incident!(id) do
    Repo.get!(Incident, id)
  end

  def get_incident_with_category!(id) do
    Repo.get!(Incident, id) |> Repo.preload(:category)
  end

  def filter_incidents(params) do
    Incident
    |> with_status(params["status"])
    |> with_category(params["category"])
    |> search(params["q"])
    |> sort(params["sort_by"])
    |> preload(:category)
    |> Repo.all()
  end

  def with_category(query, slug) when slug in [nil, ""], do: query

  def with_category(query, slug) do
    from r in query,
      join: c in assoc(r, :category),
      where: c.slug == ^slug
  end

  defp with_status(query, status) when status in ~w(pending cancelled resolved) do
    where(query, status: ^status)
  end

  defp with_status(query, _), do: query

  defp search(query, q) when q in ["", nil], do: query

  defp search(query, q) do
    where(query, [r], ilike(r.name, ^"%#{q}%"))
  end

  defp sort(query, "category") do
    from r in query,
      join: c in assoc(r, :category),
      order_by: c.name
  end

  defp sort(query, sort_by) do
    order_by(query, ^sort_option(sort_by))
  end

  defp sort_option(sort_by) do
    case sort_by do
      "name" -> :name
      "priority_asc" -> [asc: :priority]
      "priority_desc" -> [desc: :priority]
      _ -> [:id]
    end
  end

  def urgent_incidents(incident) do
    Process.sleep(2000)

    Incident
    |> where(status: :pending)
    |> where([i], i.id != ^incident.id)
    |> order_by(desc: :priority)
    |> limit(3)
    |> Repo.all()
  end
end
