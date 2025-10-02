class UserSerializer < ActiveModel::Serializer
  attributes :id, :email, :display_name, :role, :huddle_employee_id, :weekly_score

  def weekly_score
    object.weekly_score
  end
end

