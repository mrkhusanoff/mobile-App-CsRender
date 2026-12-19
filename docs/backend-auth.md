# Mobile login: how the app uses the backend

Source of truth: `api/mobile_auth.py`, `api/steam_auth.py` in the backend. The app signs in with
**Steam** (implemented) or **FACEIT** (backend flow not built yet; the button stays disabled).
**Telegram is optional**: it is linked later from the Profile tab and is never required to sign in.

## Constants

- API base: `https://csrender.uz`
- Redirect scheme: `csrender://auth?code=...` on success, `csrender://auth?error=...` on failure
  (`FlutterWebAuthenticator.callbackScheme = 'csrender'`).
- Bearer token lifetime: 7 days, no refresh. After that, sign in again.

## PKCE (every sign-in and every link)

- `verifier`: 64 random bytes from `Random.secure()`, base64url without padding (86 chars).
- `challenge` = `base64url(sha256(ascii(verifier)))` without padding (43 chars).
- New pair per attempt; the verifier stays in memory until the exchange.

## Steam sign-in

1. Open `https://csrender.uz/api/auth/steam/login?challenge=<challenge>` with
   `FlutterWebAuth2.authenticate(callbackUrlScheme: 'csrender')`.
2. Result:
   - `code=<code>`: exchange it now (single use, 60 s).
   - `error=<reason>`: `cancelled` is silent; `expired`, `steam_auth_failed`, `invalid_state`,
     `invalid_request`, `human_verification_required`, `steam_account_conflict` each show a localized message.
3. `POST /api/auth/mobile/exchange` with `{"code": "...", "code_verifier": "..."}`.
   - 200: `{"access_token", "token_type": "bearer", "expires_in"}`.
   - 400 `invalid_code`: the code is used, expired or mismatched. Restart the login.
4. `GET /api/auth/mobile/me` with `Authorization: Bearer <token>` returns
   `{"id", "username", "telegramLinked", "steamLinked", "faceitLinked"}`.
5. Store the token and the account in `flutter_secure_storage`.

## Session restore and sign-out

- On app start: read the stored token. Call `/me`. `401` clears the session and shows the login.
  A network error keeps the cached account, so the app opens offline.
- Sign out: `POST /api/auth/mobile/logout` (best effort), then clear the stored session.

## Telegram link (optional, Profile tab)

Shown only while `telegramLinked == false`.

1. New PKCE pair. `POST /api/auth/mobile/telegram/link` with the Bearer token and
   `{"mobile_challenge": "<challenge>"}`. Returns `{"url"}`. `409` if Telegram is already linked.
2. The app accepts the URL only if it is `https` on `csrender.uz`. Open it with `FlutterWebAuth2`.
3. Result:
   - `code=...`: exchange as above. The backend returns a **new token**, and the account now has a
     positive `id` and `telegramLinked: true`. Replace both in storage; the old token is revoked.
   - `error=telegram_conflict`: this Telegram already has its own profile. Nothing is merged;
     the user stays signed in as before.
   - `error=expired` / `cancelled`: the old token still works.

## API calls

- Send `Authorization: Bearer <token>` on `/api/*`.
- `telegram_user_id` queries must use the stored `user.id`, even if negative.
- `401` on any call: clear the session and show the login.
