.PHONY: help db-up db-down db-reset setup-backend setup-frontend start-all stop-all

help:
	@echo "Available commands:"
	@echo "  make db-up          - Start PostgreSQL in Docker"
	@echo "  make db-down        - Stop PostgreSQL"
	@echo "  make db-reset       - Reset database and volumes"
	@echo "  make setup-backend  - Setup Rails backend"
	@echo "  make setup-frontend - Setup React frontend"
	@echo "  make start-all      - Start all services"
	@echo "  make stop-all       - Stop all services"

db-up:
	docker-compose up -d
	@echo "Waiting for database to be healthy..."
	@sleep 5
	docker-compose ps

db-down:
	docker-compose down

db-reset:
	docker-compose down -v
	docker-compose up -d

setup-backend:
	cd backend && bundle install && rails db:create db:migrate db:seed

setup-frontend:
	cd frontend && npm install

start-all:
	@echo "Starting all services..."
	docker-compose up -d
	@echo "Database started. Start backend and frontend separately:"
	@echo "  Terminal 1: cd backend && rails server"
	@echo "  Terminal 2: cd frontend && npm run dev"

stop-all:
	docker-compose down
	@echo "All services stopped"

