# Clear existing data in development
if Rails.env.development?
  puts "Clearing existing data..."
  UserBadge.destroy_all
  ScoreEvent.destroy_all
  MayorTitle.destroy_all
  Badge.destroy_all
  User.destroy_all
  Neighborhood.destroy_all
end

puts "Creating neighborhoods..."
neighborhoods_data = [
  { name: "Garden Level", emoji: "🌿", color: "#4CAF50", huddle_neighborhood_id: "huddle_1" },
  { name: "Sky Lounge", emoji: "☁️", color: "#2196F3", huddle_neighborhood_id: "huddle_2" },
  { name: "Creative Corner", emoji: "🎨", color: "#FF9800", huddle_neighborhood_id: "huddle_3" }
]

neighborhoods = neighborhoods_data.map do |data|
  Neighborhood.create!(
    name: data[:name],
    emoji: data[:emoji],
    color: data[:color],
    huddle_neighborhood_id: data[:huddle_neighborhood_id],
    is_active: true
  )
end

puts "Created #{neighborhoods.count} neighborhoods"

puts "Creating badges..."
badges_data = [
  {
    code: "early_bird",
    name: "Early Bird",
    description: "Booked a space before 9 AM",
    icon: "🌅"
  },
  {
    code: "room_runner",
    name: "Room Runner",
    description: "Made 10 or more bookings",
    icon: "🏃"
  },
  {
    code: "neighborhood_champion",
    name: "Neighborhood Champion",
    description: "Became Mayor of a neighborhood",
    icon: "👑"
  },
  {
    code: "social_butterfly",
    name: "Social Butterfly",
    description: "Booked spaces in all neighborhoods",
    icon: "🦋"
  },
  {
    code: "consistent_contributor",
    name: "Consistent Contributor",
    description: "Earned points every day for a week",
    icon: "⭐"
  }
]

badges = badges_data.map do |data|
  Badge.create!(
    code: data[:code],
    name: data[:name],
    description: data[:description],
    icon: data[:icon]
  )
end

puts "Created #{badges.count} badges"

puts "Creating users..."
users_data = [
  { email: "alice@example.com", display_name: "Alice Rivera", huddle_employee_id: "emp_1", role: "admin" },
  { email: "bob@example.com", display_name: "Bob Chen", huddle_employee_id: "emp_2", role: "user" },
  { email: "carol@example.com", display_name: "Carol Martinez", huddle_employee_id: "emp_3", role: "user" },
  { email: "david@example.com", display_name: "David Kim", huddle_employee_id: "emp_4", role: "user" },
  { email: "emma@example.com", display_name: "Emma Wilson", huddle_employee_id: "emp_5", role: "user" },
  { email: "frank@example.com", display_name: "Frank Anderson", huddle_employee_id: "emp_6", role: "user" },
  { email: "grace@example.com", display_name: "Grace Taylor", huddle_employee_id: "emp_7", role: "user" },
  { email: "henry@example.com", display_name: "Henry Brown", huddle_employee_id: "emp_8", role: "user" },
  { email: "iris@example.com", display_name: "Iris Johnson", huddle_employee_id: "emp_9", role: "user" },
  { email: "jack@example.com", display_name: "Jack Miller", huddle_employee_id: "emp_10", role: "user" }
]

users = users_data.map do |data|
  User.create!(
    email: data[:email],
    password: "password123",
    password_confirmation: "password123",
    display_name: data[:display_name],
    huddle_employee_id: data[:huddle_employee_id],
    role: data[:role]
  )
end

puts "Created #{users.count} users"

puts "Creating score events for the current 2-week period..."
week_start = Date.today.beginning_of_week(:monday)
week_end = week_start + 13.days

# Create varied score events
neighborhoods.each do |neighborhood|
  users.each do |user|
    # Random bookings throughout the week
    booking_count = rand(3..8)
    booking_count.times do
      day_offset = rand(0..13)
      date = week_start + day_offset.days

      # Skip weekends
      next if date.wday == 0 || date.wday == 6

      hour = rand(8..17)
      occurred_at = date.to_time + hour.hours

      points = [10, 20, 30, 40].sample

      ScoreEvent.create!(
        user: user,
        neighborhood: neighborhood,
        points: points,
        source: "booking:demo_#{date}_#{user.id}_#{neighborhood.id}",
        occurred_at: occurred_at
      )
    end
  end
end

puts "Created score events"

puts "Awarding sample badges..."
# Award Early Bird badge to first 3 users
users.take(3).each do |user|
  UserBadge.create!(user: user, badge: badges.find { |b| b.code == "early_bird" })
end

# Award Room Runner badge to users with lots of bookings
users.select { |u| u.score_events.count >= 10 }.take(5).each do |user|
  badge = badges.find { |b| b.code == "room_runner" }
  UserBadge.create!(user: user, badge: badge) unless user.badges.include?(badge)
end

puts "Awarded sample badges"

puts "Computing mayors for each neighborhood..."
neighborhoods.each do |neighborhood|
  leaderboard = neighborhood.leaderboard(week_start, week_end)
  top_user = leaderboard.first

  if top_user
    MayorTitle.create!(
      neighborhood: neighborhood,
      user: top_user,
      week_start: week_start,
      week_end: week_end,
      score: top_user.total_points.to_i
    )

    # Award Neighborhood Champion badge
    champion_badge = badges.find { |b| b.code == "neighborhood_champion" }
    unless top_user.badges.include?(champion_badge)
      UserBadge.create!(user: top_user, badge: champion_badge)
    end
  end
end

puts "Mayors crowned!"

puts "\n" + "="*60
puts "Seed data created successfully!"
puts "="*60
puts "\nLogin credentials for testing:"
puts "Admin user: alice@example.com / password123"
puts "Regular user: bob@example.com / password123"
puts "\nNeighborhoods created: #{Neighborhood.count}"
puts "Users created: #{User.count}"
puts "Score events created: #{ScoreEvent.count}"
puts "Badges created: #{Badge.count}"
puts "="*60
