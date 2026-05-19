@echo off
echo ========================================
echo   Auction House - Starting Servers
echo ========================================

echo.
echo [1/2] Starting Backend on port 5000...
start "Backend" cmd /k "cd Backend && npm run dev"

echo.
echo [2/2] Starting Frontend on port 5173...
start "Frontend" cmd /k "cd Frontend && npm run dev"

echo.
echo ========================================
echo   Both servers are starting!
echo   Web App  -> http://localhost:5173
echo   API      -> http://localhost:5000
echo ========================================
pause
