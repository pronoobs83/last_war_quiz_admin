#!/bin/bash

# Quiz App - Quick Start Script
# This script helps you get the app running quickly

set -e  # Exit on error

echo "🎯 Quiz App - Quick Start"
echo "=========================="
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if PostgreSQL is running
echo "📊 Checking PostgreSQL..."
if command -v psql &> /dev/null; then
    echo -e "${GREEN}✅ PostgreSQL found${NC}"
else
    echo -e "${RED}❌ PostgreSQL not found. Please install PostgreSQL first.${NC}"
    exit 1
fi

# Check if Node.js is installed
echo "📦 Checking Node.js..."
if command -v node &> /dev/null; then
    NODE_VERSION=$(node -v)
    echo -e "${GREEN}✅ Node.js found: $NODE_VERSION${NC}"
else
    echo -e "${RED}❌ Node.js not found. Please install Node.js first.${NC}"
    exit 1
fi

# Check if Flutter is installed (check in current directory)
echo "🎨 Checking Flutter..."
if [ -d "flutter_sdk" ]; then
    export PATH="$PATH:$(pwd)/flutter_sdk/bin"
    echo -e "${GREEN}✅ Flutter SDK found in workspace${NC}"
elif command -v flutter &> /dev/null; then
    echo -e "${GREEN}✅ Flutter found in PATH${NC}"
else
    echo -e "${RED}❌ Flutter not found. Please install Flutter first.${NC}"
    exit 1
fi

# Setup Backend
echo ""
echo "🔧 Setting up Backend..."
cd quiz_backend

if [ ! -d "node_modules" ]; then
    echo "📥 Installing backend dependencies..."
    npm install
else
    echo -e "${GREEN}✅ Backend dependencies already installed${NC}"
fi

# Check if .env exists
if [ ! -f ".env" ]; then
    echo -e "${YELLOW}⚠️  .env file not found. Please create it with your database credentials.${NC}"
    echo "   See .env.example or SETUP_GUIDE.md for details."
else
    echo -e "${GREEN}✅ .env file exists${NC}"
fi

# Start backend in background
echo ""
echo "🚀 Starting backend server..."
npm start &
BACKEND_PID=$!
echo "   Backend PID: $BACKEND_PID"
sleep 5  # Wait for server to start

# Check if backend is running
if curl -s http://localhost:3000/health > /dev/null; then
    echo -e "${GREEN}✅ Backend is running at http://localhost:3000${NC}"
else
    echo -e "${RED}❌ Backend failed to start. Check the logs above.${NC}"
    kill $BACKEND_PID 2>/dev/null || true
    exit 1
fi

# Ask if user wants to seed database
echo ""
read -p "Do you want to seed the database with sample data? (y/n) " -n 1 -r
echo ""
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "🌱 Seeding database..."
    npm run seed
fi

cd ..

# Setup Flutter
echo ""
echo "🎨 Setting up Flutter app..."
cd quiz_app

if [ ! -f "pubspec.lock" ]; then
    echo "📥 Installing Flutter dependencies..."
    flutter pub get
else
    echo -e "${GREEN}✅ Flutter dependencies already installed${NC}"
fi

cd ..

# Display completion message
echo ""
echo "========================================="
echo -e "${GREEN}✅ Setup Complete!${NC}"
echo "========================================="
echo ""
echo "📍 Backend running at: http://localhost:3000"
echo "🏥 Health check: http://localhost:3000/health"
echo ""
echo "To start the Flutter app:"
echo "  cd quiz_app"
echo "  flutter run -d chrome    # For web"
echo "  flutter run              # For Android/iOS"
echo ""
echo "To stop the backend:"
echo "  kill $BACKEND_PID"
echo ""
echo "📚 Documentation:"
echo "  - README.md - Main project overview"
echo "  - SETUP_GUIDE.md - Detailed setup instructions"
echo "  - PROJECT_SUMMARY.md - Project summary"
echo ""
echo "Happy coding! 🚀"
echo ""
