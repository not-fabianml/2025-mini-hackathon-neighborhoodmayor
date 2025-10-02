# Neighborhood Mayor - Setup Guide

## Prerequisites

Before you begin, ensure you have the following installed:

- **Ruby** 3.3.5 (managed via asdf or rbenv)
- **Node.js** 22.13.0 (managed via asdf or nvm)
- **PostgreSQL** 15+ (via Docker or local installation)
- **Docker & Docker Compose** (recommended for PostgreSQL)

## Quick Start (3 Steps)

### 1. Start the Database

```bash
# Start PostgreSQL with Docker
docker-compose up -d

# Verify it's running
docker-compose ps
```

### 2. Setup and Start the Backend

```bash
cd backend

# Install dependencies
bundle install

# Create and setup database
rails db:create
rails db:migrate
rails db:seed

# Start Rails server
rails server
```

The API will be available at `http://localhost:3000`

### 3. Setup and Start the Frontend

Open a new terminal:

```bash
cd frontend

# Install dependencies
npm install

# Start development server
npm run dev
```

The app will be available at `http://localhost:5173`

## Environment Configuration

### Backend (.env file is optional, defaults are set)

If you need custom configuration, create a `.env` file in the project root:

```bash
# Copy the example
cp .env.example .env

# Edit with your values
# POSTGRES_USER=postgres
# POSTGRES_PASSWORD=postgres
# POSTGRES_DB=neighborhood_mayor_dev
# JWT_SECRET=your_secret_key
# HUDDLE_API_URL=https://api.huddle.com/graphql
# HUDDLE_API_KEY=your_huddle_api_key
```

### Frontend

Create `frontend/.env`:

```
VITE_API_URL=http://localhost:3000
```

## Demo Credentials

After running `rails db:seed`, you can log in with:

**Admin User:**
- Email: `alice@example.com`
- Password: `password123`

**Regular User:**
- Email: `bob@example.com`
- Password: `password123`

## Project Structure

```
/
├── backend/              # Rails API
│   ├── app/
│   │   ├── controllers/  # API endpoints
│   │   ├── models/       # Database models
│   │   ├── serializers/  # JSON serializers
│   │   └── services/     # Business logic (Huddle client, scoring)
│   ├── config/           # Rails configuration
│   └── db/
│       ├── migrate/      # Database migrations
│       └── seeds.rb      # Sample data
│
├── frontend/             # React + TypeScript app
│   ├── src/
│   │   ├── api/          # API clients
│   │   ├── components/   # Reusable UI components
│   │   ├── contexts/     # React contexts (Auth, Theme)
│   │   ├── pages/        # Page components
│   │   ├── types/        # TypeScript types
│   │   ├── theme.ts      # Material UI theme
│   │   ├── App.tsx       # Main app component
│   │   └── main.tsx      # Entry point
│   └── vite.config.ts    # Vite configuration
│
├── docker-compose.yml    # PostgreSQL setup
├── Makefile             # Helper commands
└── README.md            # Project documentation
```

## Available Commands

### Backend

```bash
# Database operations
rails db:create           # Create database
rails db:migrate         # Run migrations
rails db:seed            # Load sample data
rails db:reset           # Drop, create, migrate, and seed

# Server
rails server             # Start Rails server (port 3000)
rails console            # Rails console

# Testing
rspec                    # Run tests
```

### Frontend

```bash
npm run dev              # Start development server
npm run build            # Build for production
npm run preview          # Preview production build
```

### Docker

```bash
make db-up              # Start PostgreSQL
make db-down            # Stop PostgreSQL
make db-reset           # Reset database and volumes
make start-all          # Start all services
```

## API Endpoints

### Authentication
- `POST /login` - Login
- `POST /signup` - Create account
- `DELETE /logout` - Logout

### API Routes (require authentication)
- `GET /api/v1/me` - Current user profile
- `GET /api/v1/neighborhoods` - List neighborhoods with mayors
- `GET /api/v1/neighborhoods/:id` - Neighborhood details & leaderboard
- `POST /api/v1/neighborhoods/:id/recompute` - Recompute scores (admin)
- `GET /api/v1/leaderboards/global` - Global leaderboard
- `GET /api/v1/badges/mine` - Current user's badges

## Features Implemented

### Backend ✅
- ✅ Rails API-only with PostgreSQL
- ✅ JWT authentication (Devise + devise-jwt)
- ✅ 5+ entities (User, Neighborhood, ScoreEvent, MayorTitle, Badge, UserBadge, JwtDenylist)
- ✅ REST API with serializers
- ✅ Huddle GraphQL client with retry & caching
- ✅ Weekly scoring pipeline with mayor computation
- ✅ Admin-only recompute endpoint
- ✅ CORS configuration
- ✅ Seed data with demo users and neighborhoods

### Frontend ✅
- ✅ React 18 + TypeScript + Vite
- ✅ Material UI v5 with custom theme
- ✅ Fully responsive (mobile-first design)
- ✅ Dark/light mode toggle
- ✅ 3+ main screens (Home, Neighborhood Detail, Profile, Global Leaderboard)
- ✅ JWT-based authentication flow
- ✅ Protected routes
- ✅ Responsive navigation drawer (temporary on mobile, permanent on desktop)
- ✅ Neighborhood cards with current mayors
- ✅ Leaderboard tables
- ✅ Badge display system
- ✅ User profile with weekly score

### Responsive Design ✅
- ✅ Mobile-first approach
- ✅ MUI Grid, Stack, Box for layouts
- ✅ Responsive typography with breakpoints
- ✅ AppBar + Drawer navigation (swipeable on mobile)
- ✅ Responsive cards and tables
- ✅ Touch-friendly UI elements

## Troubleshooting

### Database Connection Issues

If you see connection errors:

1. Make sure PostgreSQL is running:
   ```bash
   docker-compose ps
   ```

2. Check database configuration in `backend/config/database.yml`

3. Try resetting the database:
   ```bash
   cd backend
   rails db:reset
   ```

### Port Already in Use

If port 3000 or 5173 is already in use:

**Backend:**
```bash
rails server -p 3001
```

**Frontend:** Edit `vite.config.ts` to change the port.

### JWT Token Issues

If you get 401 errors:

1. Clear browser localStorage
2. Log in again

### Docker Not Running

If Docker isn't available, install PostgreSQL locally and update `backend/config/database.yml` accordingly.

## Development Workflow

### Adding New Features

1. **Backend:** Create model → migration → controller → serializer → route
2. **Frontend:** Create TypeScript types → API client method → page/component

### Testing the Recompute Feature

1. Log in as admin (alice@example.com)
2. Navigate to a neighborhood detail page
3. Click "Recompute" button
4. Watch the leaderboard update

### Badge System

Badges are automatically awarded based on user behavior:
- **Early Bird:** Book before 9 AM
- **Room Runner:** Make 10+ bookings
- **Neighborhood Champion:** Become a mayor

## Production Deployment

### Backend

```bash
cd backend
RAILS_ENV=production rails db:migrate
RAILS_ENV=production rails assets:precompile
RAILS_ENV=production rails server
```

### Frontend

```bash
cd frontend
npm run build
# Deploy the `dist` folder to your hosting service
```

## Support

For issues or questions:
1. Check this setup guide
2. Review the main README.md
3. Check the project specification in project-spec.md

## Next Steps

After setup:
1. ✅ Log in with demo credentials
2. ✅ Explore neighborhood leaderboards
3. ✅ Check your profile and badges
4. ✅ View global leaderboard
5. ✅ (Admin) Try the recompute feature
6. ✅ Test dark/light mode toggle
7. ✅ Test responsive design on mobile

Enjoy competing for the Mayor title! 🏆

