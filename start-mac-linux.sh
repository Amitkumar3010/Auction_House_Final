#!/bin/bash
echo "========================================"
echo "  Auction House - Starting Servers"
echo "========================================"

# Start Backend
echo "[1/2] Starting Backend on port 5000..."
cd Backend && npm run dev &
BACKEND_PID=$!

# Wait a moment then start Frontend
sleep 2
echo "[2/2] Starting Frontend on port 5173..."
cd ../Frontend && npm run dev &
FRONTEND_PID=$!

echo ""
echo "========================================"
echo "  Servers running!"
echo "  Web App  -> http://localhost:5173"
echo "  API      -> http://localhost:5000"
echo "  Press Ctrl+C to stop both"
echo "========================================"

# Wait for both
wait $BACKEND_PID $FRONTEND_PID
