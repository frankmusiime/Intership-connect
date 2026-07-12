# Firestore Indexes Deployment Guide

## Overview

This app requires 16 Firestore composite indexes to function properly. These indexes were previously incomplete, causing `failed-precondition` errors across all pages and user types.

## Why You Need Indexes

Firestore automatically handles simple queries (single `where` clause). However, complex queries need explicit indexes:

- Multiple `where` conditions: `where('status').where('category')`
- `where` + `orderBy`: `where('userId').orderBy('createdAt')`

## Quick Deploy (Recommended)

### Option 1: Deploy via Firebase CLI

```bash
# Install Firebase CLI if not already installed
npm install -g firebase-tools

# Navigate to project
cd c:\Users\frank\Downloads\alu_internship_connect

# Deploy indexes
firebase deploy --only firestore:indexes
```

### Option 2: Manual Creation via Console

1. Open [Firebase Console - Firestore Indexes](https://console.firebase.google.com/v1/r/project/alu-internship-connect/firestore/indexes)
2. Click **Create Index**
3. Copy-paste each index from the list below
4. Click **Create**

## Complete Index List

### Internships Collection (6 indexes)

**Index 1: Active Internships**

- Collection: `internships`
- Fields: `status` (Asc) → `createdAt` (Desc)

**Index 2: Filter by Category**

- Collection: `internships`
- Fields: `status` (Asc) → `category` (Asc) → `createdAt` (Desc)

**Index 3: Filter by Work Mode**

- Collection: `internships`
- Fields: `status` (Asc) → `workMode` (Asc) → `createdAt` (Desc)

**Index 4: Paid Filter**

- Collection: `internships`
- Fields: `status` (Asc) → `isPaid` (Asc) → `createdAt` (Desc)

**Index 5: Founder Internships**

- Collection: `internships`
- Fields: `founderId` (Asc) → `createdAt` (Desc)

**Index 6: Skill Recommendations**

- Collection: `internships`
- Fields: `status` (Asc) → `requiredSkills` (Asc) → `createdAt` (Desc)

### Applications Collection (4 indexes)

**Index 7: Student Applications**

- Collection: `applications`
- Fields: `studentId` (Asc) → `createdAt` (Desc)

**Index 8: Internship Applications**

- Collection: `applications`
- Fields: `internshipId` (Asc) → `createdAt` (Desc)

**Index 9: Founder Applications**

- Collection: `applications`
- Fields: `founderId` (Asc) → `createdAt` (Desc)

**Index 10: Duplicate Check (Composite)**

- Collection: `applications`
- Fields: `studentId` (Asc) → `internshipId` (Asc)

### Notifications Collection (1 index)

**Index 11: User Notifications**

- Collection: `notifications`
- Fields: `userId` (Asc) → `createdAt` (Desc)

**Index 12: Unread Notifications**

- Collection: `notifications`
- Fields: `userId` (Asc) → `read` (Asc)

### Bookmarks Collection (1 index)

**Index 13: User Bookmarks**

- Collection: `bookmarks`
- Fields: `userId` (Asc) → `createdAt` (Desc)

### Startups Collection (1 index)

**Index 14: Founder Startups**

- Collection: `startups`
- Fields: `founderId` (Asc) → `createdAt` (Desc)

### Verification Requests Collection (1 index)

**Index 15: Pending Verifications**

- Collection: `verification_requests`
- Fields: `status` (Asc) → `createdAt` (Desc)

### Chats Collection (1 index)

**Index 16: Chat Threads**

- Collection: `chats`
- Fields: `participants` (Asc) → `lastMessageAt` (Desc)

## Verification

After deploying, you should see all indexes as "Enabled" in the Firebase Console.

### Common Issues After Deployment

**Still getting index errors?**

1. Wait 1-2 minutes after deployment (indexes take time to propagate)
2. Clear app cache and restart
3. Check Firebase Console to confirm indexes are "Enabled"
4. Verify the exact field names and order match the error message

**Performance Tips:**

- Indexes are auto-maintained by Firebase
- Firestore charges a small amount per index per month
- With 14 indexes, expect ~$0.18-0.36/month
- All active indexes are listed in the console for monitoring

## Code Changes Made

Updated `firestore.indexes.json` with complete index definitions. This file is the source of truth for:

- Local development (emulator uses this)
- Production deployment via Firebase CLI
- Documentation of required indexes

## References

- [Firestore Documentation](https://firebase.google.com/docs/firestore/query-data/index-overview)
- [Firebase CLI Deploy](https://firebase.google.com/docs/firestore/manage-databases/bundle-export-import)
- [Query Performance](https://firebase.google.com/docs/firestore/best-practices)
