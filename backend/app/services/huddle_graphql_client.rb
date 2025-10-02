require 'httparty'

class HuddleGraphQLClient
  include HTTParty

  base_uri ENV.fetch('HUDDLE_API_URL', 'https://api.huddle.com/graphql')
  headers 'Content-Type' => 'application/json'

  def initialize
    @api_key = ENV.fetch('HUDDLE_API_KEY', 'demo_key')
    @cache = {}
    @cache_expiry = 5.minutes
  end

  # List all neighborhoods
  def list_neighborhoods
    query = <<~GRAPHQL
      query {
        neighborhoods {
          id
          name
          floor
          building
        }
      }
    GRAPHQL

    execute_query(query, cache_key: 'neighborhoods')
  end

  # List rooms/desks by neighborhood
  def list_rooms_by_neighborhood(neighborhood_id)
    query = <<~GRAPHQL
      query {
        rooms(neighborhoodId: "#{neighborhood_id}") {
          id
          name
          type
          capacity
          neighborhoodId
        }
      }
    GRAPHQL

    execute_query(query, cache_key: "rooms_#{neighborhood_id}")
  end

  # List calendar events for a time range
  def list_calendar_events(start_date, end_date, neighborhood_id = nil)
    query = <<~GRAPHQL
      query {
        calendarEvents(
          startDate: "#{start_date}",
          endDate: "#{end_date}"
          #{neighborhood_id ? "neighborhoodId: \"#{neighborhood_id}\"" : ""}
        ) {
          id
          title
          startTime
          endTime
          attendees {
            id
            email
            name
          }
          room {
            id
            neighborhoodId
          }
        }
      }
    GRAPHQL

    execute_query(query, cache_key: nil) # Don't cache events
  end

  # List employees
  def list_employees
    query = <<~GRAPHQL
      query {
        employees {
          id
          email
          name
          department
        }
      }
    GRAPHQL

    execute_query(query, cache_key: 'employees')
  end

  private

  def execute_query(query, cache_key: nil, retry_count: 0)
    # Check cache if key provided
    if cache_key && @cache[cache_key]
      cached_data, cached_at = @cache[cache_key]
      return cached_data if Time.current - cached_at < @cache_expiry
    end

    response = self.class.post(
      '',
      headers: {
        'Authorization' => "Bearer #{@api_key}",
        'Content-Type' => 'application/json'
      },
      body: { query: query }.to_json,
      timeout: 10
    )

    if response.success?
      result = JSON.parse(response.body)

      # Cache the result if cache key provided
      @cache[cache_key] = [result, Time.current] if cache_key

      result
    else
      handle_error(response, retry_count, query, cache_key)
    end
  rescue StandardError => e
    Rails.logger.error "Huddle API Error: #{e.message}"
    # Return mock data for demo purposes
    mock_data(cache_key)
  end

  def handle_error(response, retry_count, query, cache_key)
    if retry_count < 2
      sleep(1)
      execute_query(query, cache_key: cache_key, retry_count: retry_count + 1)
    else
      Rails.logger.error "Huddle API failed after retries: #{response.code} - #{response.body}"
      mock_data(cache_key)
    end
  end

  # Mock data for demo/development when Huddle API is unavailable
  def mock_data(cache_key)
    case cache_key
    when 'neighborhoods'
      {
        'data' => {
          'neighborhoods' => [
            { 'id' => 'huddle_1', 'name' => 'Garden Level', 'floor' => '1', 'building' => 'Main' },
            { 'id' => 'huddle_2', 'name' => 'Sky Lounge', 'floor' => '10', 'building' => 'Main' },
            { 'id' => 'huddle_3', 'name' => 'Creative Corner', 'floor' => '5', 'building' => 'West' }
          ]
        }
      }
    when 'employees'
      {
        'data' => {
          'employees' => [
            { 'id' => 'emp_1', 'email' => 'alice@example.com', 'name' => 'Alice Rivera', 'department' => 'Engineering' },
            { 'id' => 'emp_2', 'email' => 'bob@example.com', 'name' => 'Bob Chen', 'department' => 'Design' }
          ]
        }
      }
    else
      {
        'data' => {
          'calendarEvents' => []
        }
      }
    end
  end
end

