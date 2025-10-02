# Neighborhood Mayor 🏆

A gamified workplace seating leaderboard where employees earn points by booking spaces in office neighborhoods. The top scorer becomes the **Mayor** of their neighborhood each week!

## Features

- 🎯 Weekly leaderboards per neighborhood
- 👑 Mayor badges for top performers
- 📊 Real-time scoring based on Huddle bookings
- 🏅 Achievement badges (Early Bird, Room Runner, etc.)
- 📱 Fully responsive Material UI interface
- 🔐 JWT authentication with Devise

## Tech Stack

### Backend
- Ruby on Rails (API-only)
- PostgreSQL
- Devise + devise-jwt for authentication
- GraphQL client for Huddle API integration

### Frontend
- React 18 with TypeScript
- Vite
- Material UI v5
- Apollo Client for GraphQL
- React Router v6

### Infrastructure
- Docker Compose for PostgreSQL
- Environment-based configuration

## Quick Start

### Prerequisites
- Ruby 3.2+ and Rails 7+
- Node.js 18+ and npm
- Docker and Docker Compose

### 1. Clone and Setup Environment

```bash
# Copy environment template
cp .env.example .env

# Edit .env with your configuration (especially HUDDLE_API_KEY)
```

### 2. Start Database

```bash
# Start PostgreSQL in Docker
docker-compose up -d

# Verify database is healthy
docker-compose ps
```

### 3. Setup Backend

```bash
cd backend

# Install dependencies
bundle install

# Setup database
rails db:create
rails db:migrate
rails db:seed

# Start Rails server
rails server
```

The API will be available at `http://localhost:3000`

### 4. Setup Frontend

```bash
cd frontend

# Install dependencies
npm install

# Start development server
npm run dev
```

The app will be available at `http://localhost:5173`

## API Endpoints

### Authentication
- `POST /auth/signup` - Create new account
- `POST /auth/login` - Login and receive JWT token

### User
- `GET /me` - Get current user profile and points

### Neighborhoods
- `GET /neighborhoods` - List all neighborhoods with mayors
- `GET /neighborhoods/:id` - Get neighborhood details and leaderboard
- `POST /neighborhoods/:id/recompute` - Recompute standings (admin only)

### Leaderboards
- `GET /leaderboards/global` - Cross-neighborhood top users

### Badges
- `GET /badges/mine` - Get current user's badges

## Database Schema

```
User: id, email, password_digest, huddle_employee_id, display_name, role
Neighborhood: id, name, emoji, color, huddle_neighborhood_id, is_active
ScoreEvent: id, user_id, neighborhood_id, points, source, occurred_at
MayorTitle: id, neighborhood_id, user_id, week_start, week_end, score
Badge: id, code, name, description, icon
UserBadge: id, user_id, badge_id, awarded_at
```

## Scoring System

- **Booking Points**: 10 points per hour of booking
- **Weekly Window**: Rolling 2-week periods starting Monday
- **Mayor Selection**: Highest points in neighborhood (ties broken by earliest to reach score)
- **Recomputation**: Nightly job or on-demand via admin endpoint

## Development Commands

### Backend
```bash
# Run migrations
rails db:migrate

# Reset database
rails db:reset

# Run console
rails console

# Run tests
rspec
```

### Frontend
```bash
# Build for production
npm run build

# Preview production build
npm run preview

# Type check
npm run type-check

# Lint
npm run lint
```

### Docker
```bash
# Start database
docker-compose up -d

# Stop database
docker-compose down

# View logs
docker-compose logs -f db

# Reset database volumes
docker-compose down -v
```

## Demo Flow (60-90 seconds)

1. **Login** → Access the app
2. **Home** → View neighborhood mayors on leaderboard cards
3. **Neighborhood Detail** → Click a neighborhood to see full leaderboard and upcoming events
4. **Recompute** → Trigger score recalculation (admin action)
5. **My Profile** → View your badges and recent score events

## Environment Variables

See `.env.example` for all required environment variables:

- `DATABASE_URL` - PostgreSQL connection string
- `JWT_SECRET` - Secret key for JWT token generation
- `HUDDLE_API_URL` - Huddle GraphQL API endpoint
- `HUDDLE_API_KEY` - Huddle API authentication key
- `FRONTEND_URL` - Frontend app URL for CORS
- `BACKEND_URL` - Backend API URL for frontend

## License

MIT

# 2025-mini-hackathon-neighborhoodmayor
