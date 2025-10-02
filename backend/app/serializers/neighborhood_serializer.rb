class NeighborhoodSerializer < ActiveModel::Serializer
  attributes :id, :name, :emoji, :color, :is_active, :current_mayor, :weekly_totals

  def current_mayor
    mayor = object.current_mayor
    return nil unless mayor

    {
      id: mayor.user.id,
      display_name: mayor.user.display_name,
      score: mayor.score
    }
  end

  def weekly_totals
    week_start = Date.today.beginning_of_week(:monday)
    week_end = week_start + 13.days
    total = object.weekly_total(week_start, week_end)

    # Get current user's score if available
    my_score = if instance_options[:current_user]
      instance_options[:current_user].neighborhood_score(object.id, week_start, week_end)
    else
      0
    end

    {
      my_score: my_score,
      top_score: object.current_mayor&.score || 0,
      total: total
    }
  end
end

