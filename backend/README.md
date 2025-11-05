# Backend for Flutter Auth Demo

Simple Node/Express backend using MongoDB Atlas and JWT for authentication.

Usage:

1. Copy `.env.example` to `.env` and fill in `MONGODB_URI` and `JWT_SECRET`.
2. Install dependencies: `npm install`
3. Start server: `npm run dev` (nodemon) or `npm start`

Endpoints:
- POST /api/auth/register  { email, password }
- POST /api/auth/login     { email, password } -> { accessToken }
- GET /api/protected      Authorization: Bearer <token>
 - POST /api/auth/refresh   { refreshToken } -> { accessToken }
 - POST /api/auth/logout    { refreshToken }

Notes:
- Tokens expire in 1 hour. The client must handle 401 and redirect to login.
 - This demo issues short-lived access tokens (15m) and longer refresh tokens (7d).
	 Refresh tokens are stored in the user document for demo purposes. In production
	 use secure storage and consider hashing refresh tokens or using a separate store.
