class BadgeSerializer < ActiveModel::Serializer
  attributes :id, :code, :name, :description, :icon, :awarded_at

  def awarded_at
    if instance_options[:user_badge]
      instance_options[:user_badge].awarded_at
    else
      nil
    end
  end
end

