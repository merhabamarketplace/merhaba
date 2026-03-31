# Merhaba — Full API Contract
### Base path: `/api/v1`
### Dev auth: All endpoints accept `X-User-Id` and `X-User-Role` headers during development (replaced by Cognito JWT at the end)
### Roles: `CUSTOMER` · `PROVIDER` · `ADMIN` · `PUBLIC` (no auth required)

---

## MODULE: Users

| Method | Endpoint | Role | Description |
|--------|----------|------|-------------|
| GET | `/users/me` | CUSTOMER, PROVIDER | Get own profile |
| PATCH | `/users/me` | CUSTOMER, PROVIDER | Update name, phone, photo |
| DELETE | `/users/me` | CUSTOMER, PROVIDER | Deactivate own account |
| GET | `/users/{id}` | ADMIN | Get any user by ID |

**GET /users/me — Response**
```json
{
  "id": "uuid",
  "email": "user@example.com",
  "firstName": "Fatima",
  "lastName": "Hassan",
  "phone": "+16195550100",
  "role": "CUSTOMER",
  "photoUrl": "https://...",
  "isActive": true,
  "createdAt": "2026-01-01T00:00:00Z"
}
```

**PATCH /users/me — Request**
```json
{
  "firstName": "Fatima",
  "lastName": "Hassan",
  "phone": "+16195550100",
  "photoUrl": "https://..."
}
```

---

## MODULE: Providers

| Method | Endpoint | Role | Description |
|--------|----------|------|-------------|
| POST | `/providers` | PROVIDER | Create provider profile (one-time setup) |
| GET | `/providers/me` | PROVIDER | Get own full provider profile |
| PATCH | `/providers/me` | PROVIDER | Update bio, location, service area |
| GET | `/providers/{id}` | PUBLIC | Get public provider profile |
| PATCH | `/providers/me/visibility` | PROVIDER | Pause or activate profile |
| POST | `/providers/me/documents` | PROVIDER | Upload license or insurance doc to S3 |
| GET | `/providers/me/documents` | PROVIDER | List own uploaded documents |
| DELETE | `/providers/me/documents/{docId}` | PROVIDER | Remove a document |

**POST /providers — Request**
```json
{
  "businessName": "Al-Amin Plumbing",
  "bio": "Licensed plumber serving San Diego for 10 years.",
  "serviceArea": "San Diego, CA",
  "isMuslimOwned": true
}
```

**GET /providers/{id} — Response**
```json
{
  "id": "uuid",
  "businessName": "Al-Amin Plumbing",
  "bio": "...",
  "serviceArea": "San Diego, CA",
  "isMuslimOwned": true,
  "isVerified": true,
  "muslimOwnedBadge": true,
  "stripeOnboardingComplete": true,
  "averageRating": 4.8,
  "totalReviews": 42,
  "totalJobsCompleted": 38,
  "responseRate": 0.95,
  "memberSince": "2026-01-01T00:00:00Z",
  "verificationStatus": {
    "identityVerified": true,
    "backgroundCheckStatus": "CLEAR",
    "licenseVerified": true
  },
  "listings": [...]
}
```

---

## MODULE: Listings

| Method | Endpoint | Role | Description |
|--------|----------|------|-------------|
| POST | `/listings` | PROVIDER | Create a service listing |
| GET | `/listings/me` | PROVIDER | Get own listings |
| GET | `/listings/{id}` | PUBLIC | Get single listing |
| PATCH | `/listings/{id}` | PROVIDER | Update listing |
| DELETE | `/listings/{id}` | PROVIDER | Delete listing |
| PATCH | `/listings/{id}/status` | PROVIDER | Pause or activate listing |
| GET | `/categories` | PUBLIC | Get all service categories |

**POST /listings — Request**
```json
{
  "categoryId": "uuid",
  "title": "Residential Plumbing Repair",
  "description": "Leak fixes, pipe replacement, water heater installation.",
  "pricingModel": "PER_JOB",
  "baseRate": 150.00,
  "rateUnit": "FIXED",
  "serviceArea": "San Diego, CA",
  "tags": ["plumbing", "leak", "water heater"]
}
```

**Pricing models:** `PER_JOB` · `SUBSCRIPTION` · `HYBRID`
**Rate units:** `FIXED` · `HOURLY`

**GET /categories — Response**
```json
[
  { "id": "uuid", "name": "Plumbing", "slug": "plumbing", "iconUrl": "..." },
  { "id": "uuid", "name": "Home Cleaning", "slug": "home-cleaning", "iconUrl": "..." },
  { "id": "uuid", "name": "Tutoring", "slug": "tutoring", "iconUrl": "..." },
  { "id": "uuid", "name": "Childcare", "slug": "childcare", "iconUrl": "..." },
  { "id": "uuid", "name": "HVAC", "slug": "hvac", "iconUrl": "..." },
  { "id": "uuid", "name": "Electrical", "slug": "electrical", "iconUrl": "..." },
  { "id": "uuid", "name": "Handyman", "slug": "handyman", "iconUrl": "..." }
]
```

---

## MODULE: Availability

| Method | Endpoint | Role | Description |
|--------|----------|------|-------------|
| PUT | `/providers/me/availability` | PROVIDER | Set weekly availability schedule |
| GET | `/providers/{id}/availability` | PUBLIC | Get provider's availability schedule |
| GET | `/providers/{id}/availability/slots` | PUBLIC | Get available time slots for a date range |

**PUT /providers/me/availability — Request**
```json
{
  "schedule": [
    { "dayOfWeek": "MONDAY", "startTime": "08:00", "endTime": "17:00" },
    { "dayOfWeek": "TUESDAY", "startTime": "08:00", "endTime": "17:00" },
    { "dayOfWeek": "SATURDAY", "startTime": "09:00", "endTime": "13:00" }
  ],
  "bufferMinutesBetweenJobs": 30,
  "advanceBookingDays": 30
}
```

**GET /providers/{id}/availability/slots?from=2026-04-01&to=2026-04-07 — Response**
```json
{
  "providerId": "uuid",
  "slots": [
    { "date": "2026-04-01", "startTime": "09:00", "endTime": "10:00", "available": true },
    { "date": "2026-04-01", "startTime": "10:00", "endTime": "11:00", "available": false }
  ]
}
```

---

## MODULE: Search

| Method | Endpoint | Role | Description |
|--------|----------|------|-------------|
| GET | `/search/providers` | PUBLIC | Search providers with filters |
| GET | `/search/providers/{id}` | PUBLIC | Alias — redirect to provider public profile |

**GET /search/providers — Query params**
```
?category=plumbing
&city=San Diego
&state=CA
&minRating=4.0
&maxRate=200
&verifiedOnly=true
&muslimOwnedOnly=false
&availableOn=2026-04-01
&page=0
&size=20
&sort=rating_desc
```

**GET /search/providers — Response**
```json
{
  "totalResults": 12,
  "page": 0,
  "size": 20,
  "results": [
    {
      "id": "uuid",
      "businessName": "Al-Amin Plumbing",
      "categoryName": "Plumbing",
      "serviceArea": "San Diego, CA",
      "averageRating": 4.8,
      "totalReviews": 42,
      "baseRate": 150.00,
      "isMuslimOwned": true,
      "isVerified": true,
      "muslimOwnedBadge": true,
      "photoUrl": "https://..."
    }
  ]
}
```

---

## MODULE: Bookings

**Booking state machine:**
`REQUESTED → ACCEPTED → CONFIRMED → IN_PROGRESS → COMPLETED → REVIEWED`
`REQUESTED → DECLINED` (provider declines)
`REQUESTED | ACCEPTED | CONFIRMED → CANCELLED` (either party cancels)

| Method | Endpoint | Role | Description |
|--------|----------|------|-------------|
| POST | `/bookings` | CUSTOMER | Submit booking request to provider |
| GET | `/bookings` | CUSTOMER, PROVIDER | List own bookings (role-filtered) |
| GET | `/bookings/{id}` | CUSTOMER, PROVIDER | Get booking detail |
| PATCH | `/bookings/{id}/accept` | PROVIDER | Accept booking request |
| PATCH | `/bookings/{id}/decline` | PROVIDER | Decline with optional message |
| PATCH | `/bookings/{id}/confirm` | CUSTOMER | Confirm after payment collected |
| PATCH | `/bookings/{id}/start` | PROVIDER | Mark job as in progress |
| PATCH | `/bookings/{id}/complete` | PROVIDER | Mark job as completed |
| PATCH | `/bookings/{id}/cancel` | CUSTOMER, PROVIDER | Cancel booking |

**POST /bookings — Request**
```json
{
  "listingId": "uuid",
  "providerId": "uuid",
  "requestedDate": "2026-04-05",
  "requestedStartTime": "10:00",
  "estimatedDurationHours": 2,
  "serviceAddress": {
    "street": "123 Main St",
    "city": "San Diego",
    "state": "CA",
    "zip": "92101"
  },
  "notes": "Please bring your own tools. Gate code is 1234."
}
```

**GET /bookings — Response**
```json
{
  "bookings": [
    {
      "id": "uuid",
      "status": "ACCEPTED",
      "listing": { "id": "uuid", "title": "Residential Plumbing Repair" },
      "provider": { "id": "uuid", "businessName": "Al-Amin Plumbing" },
      "customer": { "id": "uuid", "firstName": "Fatima" },
      "requestedDate": "2026-04-05",
      "requestedStartTime": "10:00",
      "totalAmount": 150.00,
      "platformFee": 22.50,
      "providerPayout": 127.50,
      "createdAt": "2026-03-28T10:00:00Z"
    }
  ]
}
```

**PATCH /bookings/{id}/decline — Request**
```json
{ "reason": "I am unavailable on that date." }
```

**PATCH /bookings/{id}/cancel — Request**
```json
{ "reason": "Customer requested cancellation." }
```

---

## MODULE: Payments

| Method | Endpoint | Role | Description |
|--------|----------|------|-------------|
| POST | `/payments/connect/onboard` | PROVIDER | Initiate Stripe Connect Express onboarding |
| GET | `/payments/connect/status` | PROVIDER | Check Stripe Connect onboarding status |
| POST | `/payments/connect/onboard/refresh` | PROVIDER | Refresh expired onboarding link |
| POST | `/payments/intent` | CUSTOMER | Create Stripe payment intent for booking |
| POST | `/payments/confirm` | CUSTOMER | Confirm payment, move booking to CONFIRMED |
| POST | `/payments/webhook` | PUBLIC | Stripe webhook receiver (Stripe-Signature header) |
| GET | `/payments/earnings` | PROVIDER | Provider earnings summary |
| GET | `/payments/history` | PROVIDER | Provider payout history |
| GET | `/payments/platform/summary` | ADMIN | Platform-wide earnings report |

**POST /payments/connect/onboard — Response**
```json
{
  "onboardingUrl": "https://connect.stripe.com/setup/e/...",
  "expiresAt": "2026-03-29T12:00:00Z"
}
```

**POST /payments/intent — Request**
```json
{ "bookingId": "uuid" }
```

**POST /payments/intent — Response**
```json
{
  "clientSecret": "pi_xxx_secret_xxx",
  "amount": 15000,
  "currency": "usd",
  "bookingId": "uuid"
}
```

**GET /payments/earnings — Response**
```json
{
  "totalEarned": 4250.00,
  "totalJobs": 38,
  "pendingPayout": 127.50,
  "lastPayoutDate": "2026-03-25",
  "lastPayoutAmount": 425.00,
  "platformFeesPaid": 637.50
}
```

---

## MODULE: Reviews

| Method | Endpoint | Role | Description |
|--------|----------|------|-------------|
| POST | `/bookings/{id}/review` | CUSTOMER | Submit review after COMPLETED booking |
| GET | `/providers/{id}/reviews` | PUBLIC | Get all reviews for a provider |
| GET | `/reviews/me` | CUSTOMER | Reviews I have left |
| POST | `/reviews/{id}/response` | PROVIDER | Provider responds to a review |
| DELETE | `/reviews/{id}` | ADMIN | Remove review (admin only) |

**POST /bookings/{id}/review — Request**
```json
{
  "rating": 5,
  "comment": "Excellent work, very professional and respectful.",
  "tags": ["on-time", "clean", "professional"]
}
```

**GET /providers/{id}/reviews — Response**
```json
{
  "averageRating": 4.8,
  "totalReviews": 42,
  "ratingBreakdown": {
    "5": 35,
    "4": 5,
    "3": 2,
    "2": 0,
    "1": 0
  },
  "reviews": [
    {
      "id": "uuid",
      "rating": 5,
      "comment": "Excellent work...",
      "customerName": "Fatima H.",
      "createdAt": "2026-03-20T14:00:00Z",
      "providerResponse": "JazakAllah khair for the kind words!",
      "providerResponseAt": "2026-03-21T09:00:00Z"
    }
  ]
}
```

---

## MODULE: Verification & Trust

| Method | Endpoint | Role | Description |
|--------|----------|------|-------------|
| POST | `/providers/me/verification/identity` | PROVIDER | Initiate Stripe Identity verification |
| GET | `/providers/me/verification/status` | PROVIDER | Get full verification status |
| POST | `/providers/me/verification/background-check` | PROVIDER | Initiate Checkr background check |
| GET | `/providers/me/verification/background-check/status` | PROVIDER | Poll background check status |
| PATCH | `/providers/me/verification/license` | PROVIDER | Submit license number + expiry |
| POST | `/providers/me/verification/webhook/identity` | PUBLIC | Stripe Identity webhook |
| POST | `/providers/me/verification/webhook/background-check` | PUBLIC | Checkr webhook |

**GET /providers/me/verification/status — Response**
```json
{
  "identityVerification": {
    "status": "VERIFIED",
    "verifiedAt": "2026-02-15T10:00:00Z"
  },
  "backgroundCheck": {
    "status": "CLEAR",
    "completedAt": "2026-02-16T08:00:00Z",
    "expiresAt": "2027-02-16T08:00:00Z"
  },
  "license": {
    "number": "C-38-123456",
    "expiresAt": "2027-06-01",
    "adminVerified": true
  },
  "muslimOwnedBadge": {
    "status": "APPROVED",
    "approvedAt": "2026-02-17T09:00:00Z"
  },
  "overallStatus": "FULLY_VERIFIED"
}
```

---

## MODULE: Notifications

| Method | Endpoint | Role | Description |
|--------|----------|------|-------------|
| GET | `/notifications` | CUSTOMER, PROVIDER | Get own notifications (paginated) |
| PATCH | `/notifications/{id}/read` | CUSTOMER, PROVIDER | Mark single notification as read |
| PATCH | `/notifications/read-all` | CUSTOMER, PROVIDER | Mark all notifications as read |
| GET | `/notifications/unread-count` | CUSTOMER, PROVIDER | Get unread count (for badge) |
| PUT | `/notifications/preferences` | CUSTOMER, PROVIDER | Update email/SMS preferences |

**GET /notifications — Response**
```json
{
  "unreadCount": 3,
  "notifications": [
    {
      "id": "uuid",
      "type": "BOOKING_ACCEPTED",
      "title": "Booking Accepted",
      "message": "Al-Amin Plumbing has accepted your booking for April 5.",
      "isRead": false,
      "data": { "bookingId": "uuid" },
      "createdAt": "2026-03-29T09:00:00Z"
    }
  ]
}
```

**Notification types:**
`BOOKING_REQUESTED` · `BOOKING_ACCEPTED` · `BOOKING_DECLINED` · `BOOKING_CONFIRMED` · `BOOKING_STARTED` · `BOOKING_COMPLETED` · `BOOKING_CANCELLED` · `PAYMENT_RECEIVED` · `PAYOUT_SENT` · `REVIEW_RECEIVED` · `REVIEW_RESPONSE` · `VERIFICATION_APPROVED` · `VERIFICATION_REJECTED` · `LICENSE_EXPIRING_SOON`

---

## MODULE: Admin

| Method | Endpoint | Role | Description |
|--------|----------|------|-------------|
| GET | `/admin/users` | ADMIN | List all users with filters |
| GET | `/admin/users/{id}` | ADMIN | Get user detail |
| PATCH | `/admin/users/{id}/status` | ADMIN | Suspend, ban, or reactivate user |
| GET | `/admin/providers/verification-queue` | ADMIN | Providers pending verification |
| PATCH | `/admin/providers/{id}/verify` | ADMIN | Approve or reject provider |
| PATCH | `/admin/providers/{id}/badge` | ADMIN | Grant or revoke Muslim-owned badge |
| GET | `/admin/bookings` | ADMIN | All bookings with filters |
| GET | `/admin/bookings/{id}` | ADMIN | Booking detail |
| GET | `/admin/disputes` | ADMIN | List open disputes |
| POST | `/admin/disputes/{bookingId}` | ADMIN | Open dispute on a booking |
| PATCH | `/admin/disputes/{id}/resolve` | ADMIN | Resolve dispute with outcome |
| GET | `/admin/earnings` | ADMIN | Platform earnings report |
| GET | `/admin/transactions` | ADMIN | Full transaction history |
| GET | `/admin/categories` | ADMIN | List all categories |
| POST | `/admin/categories` | ADMIN | Create new category |
| PATCH | `/admin/categories/{id}` | ADMIN | Update category |
| DELETE | `/admin/categories/{id}` | ADMIN | Delete category |

**PATCH /admin/users/{id}/status — Request**
```json
{ "status": "SUSPENDED", "reason": "Repeated reports of off-platform payment requests." }
```

**PATCH /admin/providers/{id}/verify — Request**
```json
{ "approved": true, "notes": "License verified against state database." }
```

**PATCH /admin/disputes/{id}/resolve — Request**
```json
{
  "outcome": "REFUND_CUSTOMER",
  "refundAmount": 150.00,
  "notes": "Provider did not complete agreed scope of work."
}
```

**GET /admin/earnings — Response**
```json
{
  "totalRevenue": 125000.00,
  "totalTransactions": 843,
  "totalPayouts": 106250.00,
  "platformFees": 18750.00,
  "activeProviders": 67,
  "activeCustomers": 312,
  "periodStart": "2026-01-01",
  "periodEnd": "2026-03-31"
}
```

---

## MODULE: Auth (Implemented Last — Cognito)

| Method | Endpoint | Role | Description |
|--------|----------|------|-------------|
| POST | `/auth/register` | PUBLIC | Register new user (customer or provider) |
| POST | `/auth/login` | PUBLIC | Login, returns JWT |
| POST | `/auth/logout` | CUSTOMER, PROVIDER | Invalidate token |
| POST | `/auth/refresh` | PUBLIC | Refresh access token |
| POST | `/auth/forgot-password` | PUBLIC | Send password reset email |
| POST | `/auth/reset-password` | PUBLIC | Complete password reset |
| POST | `/auth/verify-email` | PUBLIC | Verify email after registration |
| POST | `/auth/social/google/callback` | PUBLIC | Google OAuth callback |

**POST /auth/register — Request**
```json
{
  "email": "fatima@example.com",
  "password": "SecurePass123!",
  "firstName": "Fatima",
  "lastName": "Hassan",
  "phone": "+16195550100",
  "role": "CUSTOMER"
}
```

**POST /auth/login — Response**
```json
{
  "accessToken": "eyJ...",
  "refreshToken": "eyJ...",
  "expiresIn": 86400,
  "user": {
    "id": "uuid",
    "email": "fatima@example.com",
    "role": "CUSTOMER"
  }
}
```

---

## MODULE: Directory (V2)

| Method | Endpoint | Role | Description |
|--------|----------|------|-------------|
| POST | `/directory/listings` | PUBLIC | Submit a business for the directory |
| GET | `/directory/listings` | PUBLIC | Browse/search the directory |
| GET | `/directory/listings/{id}` | PUBLIC | Get directory listing detail |
| PATCH | `/directory/listings/{id}` | ADMIN | Update listing |
| POST | `/directory/listings/{id}/promote` | ADMIN | Upgrade to promoted placement |
| DELETE | `/directory/listings/{id}` | ADMIN | Remove listing |

---

## Dev Seed Data (for local testing without auth)

Seed these users directly into the database for all local development:

```sql
-- Test Customer
INSERT INTO users (id, email, first_name, last_name, role)
VALUES ('c0000000-0000-0000-0000-000000000001', 'customer@test.com', 'Fatima', 'Hassan', 'CUSTOMER');

-- Test Provider
INSERT INTO users (id, email, first_name, last_name, role)
VALUES ('p0000000-0000-0000-0000-000000000001', 'provider@test.com', 'Ibrahim', 'Al-Amin', 'PROVIDER');

-- Test Admin
INSERT INTO users (id, email, first_name, last_name, role)
VALUES ('a0000000-0000-0000-0000-000000000001', 'admin@test.com', 'Admin', 'User', 'ADMIN');
```

Pass in requests during dev:
```
X-User-Id: c0000000-0000-0000-0000-000000000001
X-User-Role: CUSTOMER
```

---

## API Summary Count

| Module | Endpoints |
|--------|-----------|
| Users | 4 |
| Providers | 8 |
| Listings | 7 |
| Availability | 3 |
| Search | 2 |
| Bookings | 9 |
| Payments | 9 |
| Reviews | 5 |
| Verification & Trust | 7 |
| Notifications | 5 |
| Admin | 16 |
| Auth (last) | 8 |
| Directory (V2) | 6 |
| **Total** | **89** |
