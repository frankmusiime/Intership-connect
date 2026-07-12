# Database Schema

## ER Diagram

```text
┌──────────────┐         ┌──────────────────┐
│   users      │1───────*│  applications    │
│  (uid, role) │         │  studentId       │
└──────┬───────┘         │  internshipId    │
       │ founderId       │  founderId       │
       │ 1               └────────┬─────────┘
       *                          │ *
┌──────▼───────┐  1     * ┌───────▼────────┐
│  startups    │──────────│  internships   │
│  status      │ startupId│  status        │
└──────┬───────┘          └────────────────┘
       │ 1
       │ *
┌──────▼───────────────┐
│ verification_requests│
└──────────────────────┘

┌──────────────┐  ┌──────────────┐  ┌──────────────┐
│  bookmarks   │  │ notifications│  │   chats      │── messages (subcol)
│ userId/iId   │  │ userId       │  │ participants │
└──────────────┘  └──────────────┘  └──────────────┘
```

## Collections

### `users/{uid}`
| field | type | notes |
|---|---|---|
| uid | string | |
| email | string | |
| fullName | string | |
| role | `student` \| `founder` \| `admin` | |
| photoUrl, phone, bio, cvUrl, portfolioUrl, linkedIn, github | string? | |
| skills, interests | string[] | lowercase recommended |
| education, experience, projects | map[] | |
| emailVerified | bool | |
| fcmTokens | string[] | for FCM fan-out |
| createdAt, updatedAt | timestamp | |

### `startups/{id}`
founderId, name, description, industry, location, website, logoUrl, bannerUrl, mission, vision, team[], socials{}, status (`pending`/`approved`/`rejected`/`suspended`), rejectionReason, createdAt, approvedAt.

### `verification_requests/{id}`
founderId, startupId, startupName, aluEmail, businessDescription, evidenceUrls[], status, note, createdAt, reviewedAt.

### `internships/{id}`
startupId, startupName, startupLogoUrl, founderId, title, titleLower, description, responsibilities[], requirements[], requiredSkills[] (lowercase), category, location, workMode, isPaid, compensation, duration, deadline, status (`draft`/`active`/`closed`), applicationCount, createdAt, updatedAt.

### `applications/{id}`
internshipId, internshipTitle, startupId, founderId, studentId, studentName, studentPhotoUrl, cvUrl, coverLetter, portfolioUrl, status (`applied`/`reviewed`/`interview`/`accepted`/`rejected`), createdAt, updatedAt.

### `chats/{chatId}` (id = sorted `uidA_uidB`)
participants[], participantNames{}, participantPhotos{}, lastMessage, lastSenderId, lastMessageAt, unread{uid: int}.

#### `chats/{chatId}/messages/{msgId}`
senderId, text, createdAt, read.

### `notifications/{id}`
userId, type, title, body, data{}, read, createdAt.

### `bookmarks/{id}`
userId, internshipId, createdAt.

## Required Indexes

Defined in `firestore.indexes.json`. They cover the standard list queries used by the app: internships by status+createdAt, internships by category/founderId, applications by student/internship, notifications by user.

## Security

See `firestore.rules` and `storage.rules`. Highlights:
- Role-based access using `users/{uid}.role`.
- Founders can only edit their own startup and internships.
- Students can only see their own applications; founders see applications to their internships.
- Chat threads are readable only by `participants`.
