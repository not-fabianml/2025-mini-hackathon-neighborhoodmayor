class WeeklyPointsService
  POINTS_PER_HOUR = 10
  MAX_DAILY_POINTS = 80 # 8 hours max per day

  def initialize(neighborhood = nil)
    @neighborhood = neighborhood
    @huddle_client = HuddleGraphQLClient.new
  end

  def recompute
    week_start = Date.today.beginning_of_week(:monday)
    week_end = week_start + 13.days

    neighborhoods = @neighborhood ? [@neighborhood] : Neighborhood.active.all

    neighborhoods.each do |neighborhood|
      sync_neighborhood_events(neighborhood, week_start, week_end)
      update_mayor_title(neighborhood, week_start, week_end)
    end
  end

  private

  def sync_neighborhood_events(neighborhood, week_start, week_end)
    # Fetch calendar events from Huddle for this neighborhood
    events_data = @huddle_client.list_calendar_events(
      week_start.to_s,
      week_end.to_s,
      neighborhood.huddle_neighborhood_id
    )

    return unless events_data.dig('data', 'calendarEvents')

    events = events_data['data']['calendarEvents']

    events.each do |event|
      process_event(event, neighborhood)
    end

    # For demo: also create some synthetic events if no real data
    create_synthetic_events(neighborhood, week_start, week_end) if events.empty?
  end

  def process_event(event, neighborhood)
    return unless event['attendees']

    start_time = Time.parse(event['startTime'])
    end_time = Time.parse(event['endTime'])
    duration_hours = ((end_time - start_time) / 1.hour).round

    event['attendees'].each do |attendee|
      user = User.find_by(huddle_employee_id: attendee['id'])
      next unless user

      # Calculate points (capped at daily max)
      points = [duration_hours * POINTS_PER_HOUR, MAX_DAILY_POINTS].min

      # Create or update score event
      ScoreEvent.find_or_create_by(
        user: user,
        neighborhood: neighborhood,
        source: "booking:#{event['id']}",
        occurred_at: start_time
      ) do |score_event|
        score_event.points = points
      end

      # Award badges based on patterns
      award_badges(user, start_time)
    end
  end

  def create_synthetic_events(neighborhood, week_start, week_end)
    # Create some demo score events for users
    users = User.limit(5)
    return if users.empty?

    (week_start..week_end).each do |date|
      next unless date.wday.between?(1, 5) # Weekdays only

      users.each do |user|
        # Random chance of booking
        next unless rand < 0.6

        points = [10, 20, 30, 40].sample
        occurred_at = date.to_time + [9, 10, 14, 15].sample.hours

        ScoreEvent.find_or_create_by(
          user: user,
          neighborhood: neighborhood,
          source: "synthetic:#{date}:#{user.id}",
          occurred_at: occurred_at
        ) do |score_event|
          score_event.points = points
        end
      end
    end
  end

  def update_mayor_title(neighborhood, week_start, week_end)
    leaderboard = neighborhood.leaderboard(week_start, week_end)
    top_user = leaderboard.first

    return unless top_user

    MayorTitle.find_or_initialize_by(
      neighborhood: neighborhood,
      week_start: week_start,
      week_end: week_end
    ).tap do |title|
      title.user = top_user
      title.score = top_user.total_points.to_i
      title.save!
    end
  end

  def award_badges(user, booking_time)
    # Early Bird badge (booking before 9am)
    if booking_time.hour < 9
      badge = Badge.find_by(code: 'early_bird')
      if badge && !user.badges.include?(badge)
        user.user_badges.create(badge: badge)
      end
    end

    # Room Runner badge (10+ bookings)
    bookings_count = user.score_events.count
    if bookings_count >= 10
      badge = Badge.find_by(code: 'room_runner')
      if badge && !user.badges.include?(badge)
        user.user_badges.create(badge: badge)
      end
    end
  end
end

