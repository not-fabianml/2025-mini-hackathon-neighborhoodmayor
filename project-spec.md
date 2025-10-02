# Prompt: “Neighborhood Mayor” – Gamified Workplace Seating

You are an expert full-stack code generator. Build a complete app called **Neighborhood Mayor**.

## What the system is

A playful leaderboard for office **neighborhoods**. Employees earn points by **booking/using spaces** inside a neighborhood during a weekly window. The top scorer per neighborhood becomes its **Mayor** (temporary title + badge). The app shows leaderboards, user profiles, and neighborhood detail pages with activity.

## High-level goals (from hackathon brief)

* **Backend:** Ruby on Rails API (CRUD) with Postgres; expose REST endpoints for **≥ 5 entities**; run DB via **docker-compose**. 
* **Frontend:** React (TypeScript) app with **≥ 3 main screens**; show live data; integrate with external **Huddle API**. 
* **External API:** Read Huddle data to award points (rooms/desks, calendar/bookings, neighborhoods). Prefer GraphQL; if the hackathon requires REST only, provide a Rails proxy that exposes minimal REST around Huddle queries.
* Ship something demo-able in 24h (focus on one golden path). 

## Core game mechanic

* Timebox: “every two weeks” starting monday rolling window.
* When a user has a qualifying **booking/event** in a neighborhood, award **points** (e.g., 10 pts per hour, cap daily).
* **Mayor** = highest points in that neighborhood this week (ties: earliest to reach score wins).
* Nightly job (or on-demand action) **recomputes standings**.

## Roles

* **User**: auth, view/join neighborhoods, see leaderboards, book seats/rooms (via Huddle), earn badges.
* **Admin**: manage neighborhoods in local DB (display name, emoji, color), adjust scoring weights, ban cheaters, and reassign mayor if needed (manual override).

---

## Technical guardrails & libraries (use these defaults)

* **Backend**: Ruby on Rails (API-only), Postgres, JWT auth (Devise + devise-jwt).
  References: Rails API-only guide, Devise-JWT docs. ([Ruby on Rails Guides][1])
* **Docker Compose**: Postgres service; mount volume; .env for creds. ([Docker Documentation][2])
* **Frontend**: React + TypeScript with **Vite**; GraphQL client = **Apollo Client**. ([vitejs][3])

---

# BACKEND (Rails API)

## Architecture

* **Project layout**: `backend/` (Rails API-only).
* **Auth**: Devise + devise-jwt; `Authorization: Bearer <token>` on API calls. ([RubyDoc][4])
* **DB**: Postgres in Docker via `docker-compose.yml` at repo root (service: `db`, port 5432). Provide seed data. ([Docker Documentation][2])
* **External API client**: Service object(s) for Huddle GraphQL:

  * Queries used: employees, neighborhoods, desks/rooms, **calendar_events / bookings** for time ranges.
  * Inject Huddle API base URL and API key via ENV; include retry & simple caching.

## Minimum entities (≥5)

1. **User** (local auth/account linking to Huddle employee ID)
2. **Neighborhood** (local catalog; may mirror Huddle ID + display overrides)
3. **ScoreEvent** (atomic point grants, e.g., “1h booking in Neighborhood A”)
4. **MayorTitle** (current mayor for neighborhood + week window)
5. **Badge** (e.g., “Early Bird”, “Room Runner”) with `UserBadge` join table

*(Optional extras for 24h stretch: `BookingSnapshot` to persist summarized Huddle events per user/day; `AdminActionLog` for overrides.)*

## REST API (example)

* `POST /auth/signup`, `POST /auth/login` → JWT
* `GET /me` → user profile & current points
* `GET /neighborhoods` → list w/ current mayor & weekly totals
* `GET /neighborhoods/:id` → leaderboard, recent ScoreEvents
* `POST /neighborhoods/:id/recompute` (admin)
* `GET /leaderboards/global` → cross-neighborhood top users
* `GET /badges/mine` → user badges

## Scoring pipeline

* **Sync job** (`/jobs/sync_weekly_points`):

  1. Pull Huddle **calendar/events** for the week by neighborhood/floor/room.
  2. Attribute each event to a user → neighborhood.
  3. Create **ScoreEvents**; roll up to weekly totals.
  4. Upsert **MayorTitle** per neighborhood.
* Expose an admin endpoint to **force recompute** for demos.

## Implementation notes

* Generate Rails API-only app; add Devise & devise-jwt; build serializers. ([Ruby on Rails Guides][1])
* Write a minimal **HuddleGraphQLClient** using `Net::HTTP` or `graphql-client`.
* ENV: `HUDDLE_API_URL`, `HUDDLE_API_KEY`, `JWT_SECRET`, `DATABASE_URL`.
* Seed: 3 neighborhoods, 10 users (linked to fake Huddle IDs), a few badges.
* Provide **OpenAPI/Swagger** if time allows (stretch goal in brief). 

## Docker & DB

* `docker-compose.yml` includes Postgres with volume & healthcheck; Rails reads creds from `.env`. Include a `Makefile` or npm scripts:

  * `make db-up`, `make db-down`, `rails db:create db:migrate db:seed`. ([Docker Documentation][2])

## Acceptance criteria (backend)

* Rails API exposes CRUD for Users, Neighborhoods, ScoreEvents, MayorTitles, Badges (≥5 entities).
* Can **recompute** weekly standings on demand.
* Pulls data from Huddle (at least one query) to influence scores. 

---

### FRONTEND (React + TS + Material UI, fully responsive)

**Architecture**

* Project layout: `frontend/` (Vite + React + TypeScript).
* UI Kit: **Material UI v5** (`@mui/material`, `@mui/icons-material`, `@emotion/react`, `@emotion/styled`).
* Data: Apollo Client (for optional Huddle reads) + Fetch/Axios for Rails API.
* Routing: `react-router-dom`.
* Auth: JWT stored in memory (fallback localStorage); attach `Authorization` header.

**Design & Responsiveness (must-haves)**

* **Mobile-first** layout; **100% responsive** across xs/sm/md/lg/xl using MUI **Grid**, **Stack**, **Box**, and **theme.breakpoints**.
* Use **Container** with sensible `maxWidth` and **responsive typography** (`<Typography variant="h3" sx={{ fontSize: { xs: 24, sm: 28, md: 32 } }} />`).
* **AppBar** + **Toolbar** at top; **Navigation Drawer**:

  * **Temporary** drawer for `xs–sm` (swipeable, toggled by menu icon).
  * **Persistent** (or `permanent`) drawer for `md+`.
* Cards & Lists: use **Card**, **CardHeader**, **CardContent**, **List**, **ListItem**, with spacing via `theme.spacing`.
* Tables & Dense Data: use **DataGrid** (from `@mui/x-data-grid`) if time permits; otherwise **Table** with sticky header and responsive collapse on `xs`.
* Forms use **TextField**, **Select**, **Switch**, **FormControl**, with validation hints (`helperText`, `error`).
* **Color mode** toggle (light/dark) via theme; store preference locally.

**Theme**

* Create a custom MUI theme in `src/theme.ts`:

  * Palette: primary/secondary + success/warning/error.
  * Typography scale tuned for readability on mobile.
  * Component defaults (e.g., `MuiButton` default `variant="contained"`).
* Wrap app in `<ThemeProvider>` and `<CssBaseline />`.

**Screens (≥3)**

1. **Home / Leaderboards**

   * Responsive grid of **Neighborhood** cards: mayor (avatar/name/score), runner-up, weekly totals bar.
   * On `xs`, use a vertical list; on `md+`, a 3–4 column grid.
2. **Neighborhood Detail**

   * Header with name + emoji/color chip.
   * Leaderboard table (collapses to list on mobile).
   * Right rail (md+) / bottom section (xs) with **Upcoming events** (Huddle-sourced read).
3. **My Profile**

   * User card (avatar, display name).
   * **Badges** grid (wrapping on `xs`).
   * Recent **ScoreEvents** list.

**Components to generate**

* `components/layout/AppShell.tsx` (AppBar, Drawer, responsive nav).
* `components/neighborhoods/NeighborhoodCard.tsx`
* `components/leaderboard/LeaderboardTable.tsx`
* `components/badges/BadgeGrid.tsx`
* `components/charts/WeeklyTotalsChart.tsx` (any lightweight lib or simple `<svg>`; ensure responsive width w/ `Box sx={{ width: '100%' }}`).
* `theme.ts`, `hooks/useAuth.ts`, `providers/ApolloProvider.tsx`, `providers/ThemeProvider.tsx`.

**Accessibility**

* All interactive components have **ARIA labels**.
* Sufficient color contrast (check palette).
* Keyboard focus visible; Drawer closable with `Esc`.

**Acceptance criteria (frontend)**

* Uses **Material UI** across all interactive and layout elements.
* Layouts are **fully responsive** for xs → xl.
* Three screens implemented with live data from Rails.
* At least one visible widget reads **Huddle** (e.g., “Upcoming events in this neighborhood”).

## UI details

* Minimal, fun branding; **logo placeholder** asset to be replaced later.
* Include a small chart (bar/line) for weekly totals (stretch objective mentions visualization). 

## Huddle integration (client usage)

* For demo speed, call **Rails** for all writes/aggregations.
* For “live” feel, optionally call Huddle via Apollo on the Neighborhood page to show **upcoming events** inside that neighborhood (read-only). ([Apollo GraphQL][5])

## Acceptance criteria (frontend)

* Auth flow (login), nav, 3+ screens, live data from Rails.
* One visible widget that is clearly backed by **Huddle data** (e.g., “Upcoming events in this neighborhood” list). 

---

## Data model (sketch)

```
User(id, email, password_digest, huddle_employee_id, display_name, role)
Neighborhood(id, name, emoji, color, huddle_neighborhood_id, is_active)
ScoreEvent(id, user_id, neighborhood_id, points, source, occurred_at)
MayorTitle(id, neighborhood_id, user_id, week_start, week_end, score)
Badge(id, code, name, description, icon)
UserBadge(id, user_id, badge_id, awarded_at)
```

---

## API contracts (examples)

**GET /neighborhoods**

```json
[
  {
    "id": 1,
    "name": "Garden Level",
    "emoji": "🌿",
    "currentMayor": {"id": 9, "displayName": "A. Rivera", "score": 120},
    "weeklyTotals": {"myScore": 70, "topScore": 120}
  }
]
```

**GET /neighborhoods/:id**

```json
{
  "id": 1,
  "name": "Garden Level",
  "leaderboard": [
    {"userId": 9, "name": "A. Rivera", "score": 120},
    {"userId": 3, "name": "J. Wu", "score": 95}
  ],
  "recentScoreEvents": [
    {"userId": 3, "points": 10, "source": "booking", "occurredAt": "2025-10-02T09:00:00Z"}
  ]
}
```

---

## Tasks for the agent (generate code & configs)

### Backend

* Create Rails API-only app; add Devise + devise-jwt; add models/migrations/seed; controllers & serializers; policy checks for admin. ([Ruby on Rails Guides][1])
* Add `docker-compose.yml` with Postgres and `.env` template. ([Docker Documentation][2])
* Implement `HuddleGraphQLClient` with methods:

  * `listNeighborhoods()`, `listRoomsByNeighborhood()`, `listCalendarEvents(range, neighborhoodId)` and `listEmployees()`
* Implement `/jobs/sync_weekly_points` service that:

  * Pulls events from Huddle for [week_start, week_end];
  * Maps events → ScoreEvents; aggregates → MayorTitle.

### Frontend

* Scaffold Vite React TS app; configure Apollo Client & API base URLs. ([vitejs][3])
* Build screens: Home/Leaderboards, Neighborhood Detail, My Profile; auth forms.
* Add a simple chart for weekly neighborhood totals (any small chart lib is fine).

---

## Stretch goals (optional)

* Swagger/OpenAPI for Rails; admin UI polish; webhooks for live updates; CI pipeline. 

## Demo script (60–90s)

1. Login → 2) Home shows mayors → 3) Open a neighborhood to see leaderboard + events → 4) Trigger **Recompute** to crown a new mayor → 5) Show your profile & badges.

---

### References

* **Rails API-only** quickstart. ([Ruby on Rails Guides][1])
* **Devise JWT** usage & flow. ([RubyDoc][4])
* **Docker Compose + Postgres** samples. ([Docker Documentation][2])
* **Vite + React + TS** setup. ([vitejs][3])
* **Apollo Client** for GraphQL reads (optional on FE). ([Apollo GraphQL][5])

---

> Generate the full codebase with this structure:

```
/backend (Rails API)
/frontend (Vite React TS)
/docker-compose.yml (Postgres)
/README.md (run scripts + .env.example)
```

Follow the contracts and acceptance criteria above. Keep scope tight and favor demo-ability.

[1]: https://guides.rubyonrails.org/api_app.html?utm_source=chatgpt.com "Using Rails for API-only Applications - Ruby on Rails Guides"
[2]: https://docs.docker.com/reference/samples/postgres/?utm_source=chatgpt.com "PostgreSQL samples | Docker Docs"
[3]: https://vite.dev/guide/?utm_source=chatgpt.com "Getting Started | Vite"
[4]: https://www.rubydoc.info/gems/devise-jwt/0.3.0?utm_source=chatgpt.com "File: README — Documentation for devise-jwt (0.3.0)"
[5]: https://www.apollographql.com/docs/react?utm_source=chatgpt.com "Introduction to Apollo Client - Apollo GraphQL Docs"





# 2) **Nested Cursor Rules** (precise, action-oriented)

Paste this into your repo as `.cursorrules` (or wherever you keep Cursor rules). They’re **nested by path** so the AI behaves differently per area. Adjust globs as needed.

```yaml
# Root rules apply everywhere
- where: "**/*"
  priority: 10
  rules:
    - Always generate production-ready, runnable code (no pseudo-code, no TODO placeholders).
    - Prefer strong typing and explicit exports.
    - Write small, composable modules and co-locate tests when feasible.
    - Add brief docstrings/comments for non-trivial logic.
    - When making changes, include all necessary imports, types, and wiring.
    - Keep external deps minimal; justify additions in code comments.

# FRONTEND rules
- where: "frontend/**"
  priority: 20
  rules:
    - Use React + TypeScript with Vite.
    - Use Material UI v5 for all UI primitives (AppBar, Drawer, Grid, Stack, Box, Typography, Card, Button, TextField).
    - Implement mobile-first, fully responsive UIs using MUI Grid/Stack/Box and theme breakpoints.
    - Use ThemeProvider + CssBaseline and a centralized theme in src/theme.ts.
    - Use responsive patterns: temporary Drawer for xs/sm, permanent/persistent for md+.
    - Keep components pure and presentational; lift data fetching to page-level or dedicated hooks.
    - Prefer controlled components for forms; surface validation via helperText/error.
    - Never hardcode colors; use theme palette and spacing.
    - Ensure accessibility: aria-labels, roles, focus management, keyboard navigation.
    - File structure:
      - pages/: top-level screens (Home, NeighborhoodDetail, Profile)
      - components/: reusable UI (layout, cards, tables, charts)
      - providers/: Theme, Apollo, Auth context
      - hooks/: data and UI hooks
      - api/: API clients (typed)
      - types/: shared TS types

# FRONTEND data layer
- where: "frontend/src/api/**"
  priority: 25
  rules:
    - Create typed clients:
        - railsClient.ts for REST to backend (attach JWT header)
        - huddleClient.ts for GraphQL (Apollo or lightweight fetch wrapper)
    - All API methods return typed responses; define DTOs under frontend/src/types.
    - Handle loading/error states explicitly in pages.

# BACKEND rules
- where: "backend/**"
  priority: 20
  rules:
    - Rails API-only; use Postgres; JWT auth via devise-jwt.
    - Implement REST endpoints for Users, Neighborhoods, ScoreEvents, MayorTitles, Badges.
    - Provide serializers that match the frontend contracts.
    - Add a service object for Huddle GraphQL calls; read config from ENV; include simple retry.
    - Include a recompute action (admin-protected) for weekly standings.
    - Seed script must provide demo-ready data.

# BACKEND tests & quality
- where: "backend/{app,spec}/**"
  priority: 25
  rules:
    - Write request specs for critical endpoints (leaderboards, recompute).
    - Add model specs for scoring aggregation.
    - Lint for Rails best practices where quick to add.

# DOCKER/COMPOSE rules
- where: "{docker-compose.yml,**/*.env.example}"
  priority: 30
  rules:
    - docker-compose must define Postgres with volumes and healthcheck.
    - Provide .env.example with all required variables: DATABASE_URL or discrete vars, JWT_SECRET, HUDDLE_API_URL, HUDDLE_API_KEY, FRONTEND_URL, BACKEND_URL.

# GRAPHQL (Huddle) integration rules
- where: "**/*"
  priority: 15
  rules:
    - Prefer minimal query sets (employees, neighborhoods, calendar_events) to keep demo fast.
    - Paginate or window queries by current week.
    - Cache responses briefly (in-memory) when helpful for demo.

# GIT hygiene
- where: "**/*"
  priority: 5
  rules:
    - Make cohesive commits with imperative messages (e.g., "Add responsive MUI AppShell with drawer").
    - Do not commit secrets; use .env and .env.example.

# PERFORMANCE & UX
- where: "frontend/**"
  priority: 18
  rules:
    - Avoid layout shift: reserve image/card heights with Box sx.
    - Debounce expensive filters/search; lazy-load charts/tables if needed.
    - Prefer CSS for animations; if using JS, keep it minimal.

# ERROR HANDLING
- where: "**/*"
  priority: 12
  rules:
    - Surface user-friendly errors with retry actions.
    - Log technical details to console/server (not user UI).
```

---

Want me to also emit a **ready-to-paste MUI AppShell** (AppBar + responsive Drawer + routes) and a **theme.ts** starter so you can vibecode immediately?
