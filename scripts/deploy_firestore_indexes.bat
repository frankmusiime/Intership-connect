@echo off
REM Deploy Firestore Indexes (Windows)
REM Run this script to deploy all composite indexes to your Firebase project

echo.
echo 🚀 Deploying Firestore Indexes...
echo.

REM Check if Firebase CLI is installed
firebase --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Firebase CLI not found. Installing...
    call npm install -g firebase-tools
    if errorlevel 1 (
        echo ❌ Failed to install Firebase CLI
        echo Please install Node.js first: https://nodejs.org/
        pause
        exit /b 1
    )
)

REM Check if user is logged in
firebase projects:list >nul 2>&1
if errorlevel 1 (
    echo 📝 Logging into Firebase...
    call firebase login
)

REM Deploy Firestore indexes
echo.
echo 📦 Deploying indexes from firestore.indexes.json...
call firebase deploy --only firestore:indexes

echo.
if errorlevel 1 (
    echo ❌ Deployment failed. Check the error above.
    pause
    exit /b 1
)

echo ✅ Deployment complete!
echo.
echo 📌 Next steps:
echo 1. Wait 1-2 minutes for indexes to be fully enabled
echo 2. Check Firebase Console: https://console.firebase.google.com/v1/r/project/alu-internship-connect/firestore/indexes
echo 3. Verify all indexes show 'Enabled' status
echo 4. Restart your Flutter app
echo.
echo For more details, see FIRESTORE_INDEXES_GUIDE.md
echo.
pause
