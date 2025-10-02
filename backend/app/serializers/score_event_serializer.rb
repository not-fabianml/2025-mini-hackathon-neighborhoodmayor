class ScoreEventSerializer < ActiveModel::Serializer
  attributes :id, :user_id, :neighborhood_id, :points, :source, :occurred_at, :user_name

  def user_name
    object.user.display_name
  end
end

