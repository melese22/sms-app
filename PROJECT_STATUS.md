# Finot School Management System — Project Status

_Last updated: 2026-08-24 · Maintained across sessions. Update after every work block._

---

## 1. System Map (where everything lives)

| Component | Location | Stack | Repo |
|---|---|---|---|
| **Student mobile app** | `Desktop\FinotSchool\student_app` | Flutter + Provider + Dio | github.com/melese22/sms-app (`main`) |
| **API backend** | `Desktop\Student_mangement_system_backend` | Node 20 ESM, Express 4, direct `pg`, Hasura (legacy actions), Redis (JWT blacklist), pdfkit | separate git repo |
| **Database** | Neon PostgreSQL 17 (`neondb`, us-east-1, pooler) | 128 tables, 9 schemas + Hasura catalog | creds in backend `.env` (**never commit**) |

- App ↔ API contract: base `http://localhost:3003/api/v1` (Android emulator → `10.0.2.2`), envelope `{success, data}`, errors `{success:false, code, message}`.
- Full mobile contract documented in backend `docs/STUDENT_MOBILE_APP.md`.
- Backend deploy target: Render (`render.yaml`). Local dev via docker-compose (app :3003, hasura :8082, redis).

---

## 2. ✅ What Is DONE

### Flutter app (all committed & pushed through `ba50e0d`)
- Complete UI: Login, Home dashboard, Timetable, Grades (term filter, by-exam/by-subject), Attendance, Fees, Announcements (+detail sheet), Resources (search + external open), Account (change password), More menu.
- Auth: login gated to STUDENT role, secure-storage session, auto-login, splash/auth-gate flow.
- Report card: real PDF download → temp dir → open/share (`open_file` + `share_plus`).
- Platform-aware API base URL + `--dart-define=API_BASE_URL` override.
- `INTERNET` permission added to Android main manifest (release builds fixed).
- Session JSON now uses `dart:convert` (broken hand-rolled parser removed).
- Code-quality pass: explicit model types in screens, context-across-async-gap fixes, unused imports removed.
- Tests: 2 widget smoke tests (login renders, empty form blocked) — passing. Analyzer: clean.

### Backend
- ~380 routes / 26 routers mounted under `/api/v1`; global error handler; catchAsync everywhere.
- Auth: bcrypt(12), JWT HS256 w/ Hasura-style claims, Redis token blacklist, rate limits (global 500/15m, auth 20/15m), helmet, tenant scoping from JWT.
- Student portal endpoints verified to match app exactly (dashboard, profile, timetable, attendance, exams, report-card PDF, fees, announcements, change-password, resources section/access).
- Grading engine: draft→submitted→verified→locked state machine; students see only PUBLISHED exams + verified/locked marks; regression-tested.
- Neon-aware pg pool config (pooler vs direct sizing, SSL).
- Docs: ARCHITECTURE.md, SECURITY.md, API_REFERENCE.md, STUDENT_MOBILE_APP.md.
- Unit tests: **14/14 passing** (`npm test`, offline-runnable).

### Verified end-to-end facts
- All 12 app-called endpoints exist with matching paths/params/response shapes. Contract: COMPATIBLE.
- DB seeded: 144 students/users, 4 classes, 4 sections, 20 teachers, 12 timetable slots, 8 subjects, 1 active term/year, 70 attendance rows (single date), 144 fee assignments.

---

## 3. 🔴 Critical Issues (known, unfixed)

1. **Backend privilege escalation**: `ACTION_SECRET` embedded inside every JWT payload (`src/utils/auth.js:24`) + `protectAction` trusts body `session_variables` unvalidated → any student can impersonate admin on `/academic/*` action endpoints. Fix: remove claim from JWT, validate/lock down action routes behind requireTenant+requireRole.
2. **DB dump in git history**: backend repo tracks `sms_backup.dump` (plus `docker-compose.yml.bak`, uploaded PDFs). Remove from git, rotate secrets (DB password was also shared in chat once — rotate in Neon console).
3. **Flutter 401 death-loop**: 401 → `authService.logout()` directly bypasses AuthProvider → status stays authenticated forever; logout POST re-401s → infinite request chain (`main.dart:33`, `api_client.dart:31–33`). Route 401 through guarded AuthProvider.logout().
4. **First-frame crash on every screen**: screens use `provider.data!` before loads start (loads begin in postFrameCallback) → red/grey flash ×3 at cold start (IndexedStack). Add bare `if (data == null) return LoadingWidget()`.
5. **Cross-student data leak in app**: providers never reset on logout → next login flashes previous student's data. Add provider `reset()` called by AuthProvider.logout().

## 🟡 Important Risks (unfixed)

**Flutter**
- Hard-cast `fromJson` in all models (one null field kills whole screen). Safe-pattern exists in grades model lines 126–128 — replicate.
- `average_percent` typed `String` in models/grades.dart:63 but `num` in models/dashboard.dart:113 — one is wrong vs API.
- `num.parse` on raw money strings crashes Fees build (fees_screen.dart:100–104).
- Pull-to-refresh dead: timetable non-class days, announcements empty state, short lists on Android (ClampingScrollPhysics).
- `tryAutoLogin` unguarded → stuck splash on corrupt cache (auth_provider.dart:22–31).
- `AuthStatus.loading` swaps login screen for splash → typed credentials lost (main.dart:87).
- Services reconstructed in build() while providers keep first instances (main.dart:29–35).
- Error details swallowed everywhere (`catch (e) { _error = 'Failed…' }`); stale-data refresh failures invisible.
- `Roboto` font referenced but never bundled/published (silent fallback OK on Android only).

**Backend**
- Students can fetch any published school resource by ID regardless of section sharing (listing scoped, fetch-by-id not) — `resourceService.js`.
- Grade summary INNER JOIN on exam_schedules drops NULL-schedule marks → summary ≠ marks list/PDF (`gradingReadService.js:88`).
- TLS `rejectUnauthorized:false` (config/db.js:29); CORS fails open to any origin if unset.
- Auth rate limit 20/15min per IP may throttle NAT'd schools.
- change-password: no Joi schema → 500 instead of 400 on missing fields.
- Leftover debug `console.log('Login result:', …)` in loginController.js:18.
- Uncommitted migration-dir renames sitting in backend working tree.

## 🟢 Data readiness (why screens look empty today)

Empty tables until workflows run: `examresults` 0 rows + schedules all `draft` (→ Grades/report-card need exam PUBLISHED + marks entered→verified→locked), `invoices` 0 (Fees), announcements 0, resources 0, report_cards 0, attendance only one date. Seed/demo scripts exist: `npm run seed:demo`, `seed:grading`, etc.

---

## 4. 📋 Roadmap — Next Steps (priority order)

1. **Security cleanup**: remove `sms_backup.dump`/`.bak` from git (+BFG/filter-repo if history matters), rotate Neon DB password + ACCESS_TOKEN_SECRET/ACTION_SECRET, fix ACTION_SECRET-in-JWT + session_variables validation.
2. **Flutter stability batch**: fix 401→AuthProvider flow; guard tryAutoLogin; add data==null loading guards; reset providers on logout; keep login screen during loading.
3. **Flutter correctness batch**: null-safe fromJson across models; unify average_percent typing; replace num.parse money parsing; fix pull-to-refresh gaps; surface server error messages.
4. **Seed grading scenario end-to-end**: publish exam → enter marks → verify → lock → verify Grades screen + report-card PDF against live Neon data.
5. **Polish**: bundle font or drop constant; branding (app label "student_app" → Finot Student, launcher icon, splash); README rewrite; StatCard overflow; attendance pagination hint.
6. **Testing/CI**: integration tests for portal routes; more widget/provider tests; CI pipeline both repos.
7. **Later/features**: fee payments (Chapa vars exist), push notifications, refresh-token flow (documented as intentionally absent).

---

## 5. Commands Cheat-Sheet

```bash
# Flutter app
cd Desktop\FinotSchool\student_app
flutter analyze && flutter test
flutter run                      # uses localhost:3003 (10.0.2.2 on Android emulator)
flutter run --dart-define=API_BASE_URL=https://your-host/api/v1

# Backend
cd Desktop\Student_mangement_system_backend
npm test                         # unit tests (offline)
npm run dev                      # nodemon on :3003
npm run up / down / migrate / seed   # docker-compose + hasura migrations + seeds
```

**Session log:** 2026-08-24 — reviewed full stack; fixed manifest permission + session JSON; committed ba50e0d; ran full-stack audit (findings above); created this status file.
