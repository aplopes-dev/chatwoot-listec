#!/bin/bash

# Chatwoot Production Deployment Script
# Usage: ./deploy.sh

set -e

echo "🚀 Starting Chatwoot Production Deployment..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if running as root
if [[ $EUID -eq 0 ]]; then
   print_error "This script should not be run as root for security reasons"
   exit 1
fi

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    print_error "Docker is not installed. Please install Docker first."
    exit 1
fi

# Check if Docker Compose is installed
if ! command -v docker-compose &> /dev/null; then
    print_error "Docker Compose is not installed. Please install Docker Compose first."
    exit 1
fi

# Check if .env file exists
if [ ! -f ".env" ]; then
    print_error ".env file not found. Please create one based on .env.example"
    exit 1
fi

# Backup existing data (if any)
print_status "Creating backup of existing data..."
if docker volume ls | grep -q chatwoot-listec_postgres_data; then
    docker run --rm -v chatwoot-listec_postgres_data:/data -v $(pwd)/backups:/backup alpine tar czf /backup/postgres_backup_$(date +%Y%m%d_%H%M%S).tar.gz -C /data .
    print_status "PostgreSQL backup created in ./backups/"
fi

# Pull latest images
print_status "Pulling latest Chatwoot images..."
docker-compose -f docker-compose.production.yaml pull

# Stop existing containers
print_status "Stopping existing containers..."
docker-compose -f docker-compose.production.yaml down

# Start services
print_status "Starting Chatwoot services..."
docker-compose -f docker-compose.production.yaml up -d

# Wait for services to be ready
print_status "Waiting for services to start..."
sleep 30

# Run database migrations
print_status "Running database migrations..."
docker-compose -f docker-compose.production.yaml exec -T rails bundle exec rails db:create db:migrate

# Precompile assets (if needed)
print_status "Precompiling assets..."
docker-compose -f docker-compose.production.yaml exec -T rails bundle exec rails assets:precompile

# Create initial admin user (only on first deploy)
if [ "$1" = "--setup" ]; then
    print_status "Setting up initial admin user..."
    print_warning "Please follow the prompts to create your admin user:"
    docker-compose -f docker-compose.production.yaml exec rails bundle exec rails db:seed
fi

# Check if services are running
print_status "Checking service health..."
if docker-compose -f docker-compose.production.yaml ps | grep -q "Up"; then
    print_status "✅ Chatwoot is running successfully!"
    print_status "🌐 Access your application at: https://yourdomain.com"
    print_status "📊 Monitor logs with: docker-compose -f docker-compose.production.yaml logs -f"
else
    print_error "❌ Some services failed to start. Check logs with:"
    print_error "docker-compose -f docker-compose.production.yaml logs"
    exit 1
fi

echo ""
print_status "🎉 Deployment completed successfully!"
print_warning "Don't forget to:"
print_warning "1. Configure your domain DNS to point to this server"
print_warning "2. Set up SSL certificates"
print_warning "3. Configure email settings in .env"
print_warning "4. Set up regular backups"
