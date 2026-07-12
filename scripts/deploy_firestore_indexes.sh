#!/bin/bash
# Deploy Firestore Indexes
# Run this script to deploy all composite indexes to your Firebase project

echo "🚀 Deploying Firestore Indexes..."
echo ""

# Check if Firebase CLI is installed
if ! command -v firebase &> /dev/null; then
    echo "❌ Firebase CLI not found. Installing..."
    npm install -g firebase-tools
fi

# Check if user is logged in to Firebase
if ! firebase projects:list > /dev/null 2>&1; then
    echo "📝 Logging into Firebase..."
    firebase login
fi

# Deploy only Firestore indexes
echo "📦 Deploying indexes from firestore.indexes.json..."
firebase deploy --only firestore:indexes

echo ""
echo "✅ Deployment complete!"
echo ""
echo "📌 Next steps:"
echo "1. Wait 1-2 minutes for indexes to be fully enabled"
echo "2. Check Firebase Console: https://console.firebase.google.com/v1/r/project/alu-internship-connect/firestore/indexes"
echo "3. Verify all indexes show 'Enabled' status"
echo "4. Restart your Flutter app"
echo ""
echo "For more details, see FIRESTORE_INDEXES_GUIDE.md"
