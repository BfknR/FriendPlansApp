# Progress

## Current
Weeks 7-8, the Flutter client: steps 1 (login and group list), 2 (schedule editor) and 3 (groups) of 7 are done, and the app has its own look. Next: step 4, the availability response (backend)

## Done
- Project defined (see Obsidian: 06 - Projects/Friend Plans App)
- Repo set up, on GitHub (`main`)
- PostgreSQL 18 installed (Homebrew, running as a background service on port 5432)
- Bruno installed
- PostgreSQL VS Code extension (Microsoft) installed and connected to `sqlbolt`
- Practice database `sqlbolt` created
- `practice/sqlbolt/01_movies.sql`: rerunnable script (DROP + CREATE + seed) for the `movies` table,
  with an identity primary key, NOT NULL on every column and the 14 SQLBolt movies
- `practice/sqlbolt/02_select.sql`: SQLBolt lesson 1 exercises
- `practice/sqlbolt/03_where.sql`: SQLBolt lesson 2 exercises (`WHERE`, `BETWEEN`, `NOT BETWEEN`)
- `practice/sqlbolt/04_text.sql`: lesson 3 (`=` on text, `LIKE`, `!=`)
- `practice/sqlbolt/05_order_limit.sql`: lesson 4 (`ORDER BY`, `DESC`, `DISTINCT`, `LIMIT`, `OFFSET`)
- `practice/sqlbolt/06_cities.sql`: rerunnable script for `north_american_cities` (12 rows)
- `practice/sqlbolt/07_review.sql`: lesson 5 review queries
- `practice/sqlbolt/08_boxoffice.sql`: rerunnable script for `boxoffice` (foreign key to `movies`, 14 rows)
- `practice/sqlbolt/09_joins.sql`: lesson 6 (`JOIN ... ON`)
- `practice/sqlbolt/10_buildings.sql`: rerunnable script for `buildings` (4 rows) and `employees` (13 rows, foreign key to `buildings`)
- `practice/sqlbolt/11_outer_joins.sql`: lessons 7-8 (`LEFT JOIN`, `IS NULL`)
- `practice/sqlbolt/12_expressions.sql`: lesson 9 (expressions, `AS`)
- `practice/sqlbolt/13_aggregates.sql`: lessons 10-11 (aggregates, `GROUP BY`, `HAVING`)
- `practice/sqlbolt/14_execution_order.sql`: lesson 12 (full query order, sorting by an alias)
- `practice/sqlbolt/15_modify_data.sql`: lessons 13-15 (`INSERT ... RETURNING`, `UPDATE`, `DELETE`)
- `practice/sqlbolt/16_alter.sql`: lessons 17-18 (`ALTER TABLE`, add/drop column, `DEFAULT`)

- `practice/MoviesApi`: Minimal API on .NET 10, written by me. CRUD for movies (`GET`, `GET /{id}`, `POST`, `PUT`, `DELETE`)
  with EF Core over the `sqlbolt` database, and a Bruno collection in `practice/MoviesApi/MoviesApi`
- `FriendPlans.slnx` with `src/Domain` (class library) and `tests/Domain.Tests` (xUnit)
- `DayAvailability`: one day as an `int` mask (bit 0 = 00:00-01:00, 1 = free), with `IsFree` and `FromHours`
- `AvailabilityCalculator`: `CountFree` (friends free at each hour) and `FindWindows` (joins hours with at least `minFree` people),
  `RankWindows` (most people, then longest) and `FindBestWindows` (all of it, for a whole week)
- `TimeWindow`: a result, with date, start, end and people (the lowest count in the window)
- `WeeklySchedule`: a friend's usual week, one `DayAvailability` per day of the week. `ForDate` gives the hours for a date;
  days not filled in count as busy, and `Exceptions` for specific dates go before the usual week
- Repo polished for being public: new README (written by Claude), MIT license, GitHub description and topics.
  Checked the git history for secrets: none found

- `src/Infrastructure`: `FriendPlansDbContext` with `users` and `weekly_schedules` (one row per user, one mask column per day,
  `user_id` is both primary and foreign key), and the first migration. Local database: `friend_plans`
- `src/Api`: `GET /me/schedule` (an empty week if nothing is saved) and `PUT /me/schedule` (creates or replaces it, `400` for
  invalid masks), with a fixed user 1. Bruno collection in `src/Api/FriendPlansApp`
- `schedule_exceptions` table (primary key `user_id` + `date`) and `PUT`, `DELETE` and `GET /me/exceptions`
  (`GET` lists today's and future ones, ordered by date; `DELETE` returns `204` even if there was nothing to delete)
- `groups` and `memberships` (join table, primary key `group_id` + `user_id`). `POST /groups` (creator becomes a member,
  in a transaction), `GET /groups` (mine, by name), `GET /groups/{id}` (with members). Groups I'm not in always give `404`
- `GET /groups/{id}/availability?weekStart=...&minFree=...`: loads members, weeks and that week's exceptions in 4 queries,
  turns them into Domain `WeeklySchedule`s with `WeeklyScheduleRow.ToDomain` and returns `FindBestWindows`
- `DayAvailability.IsValidMask`: only bits 0 to 23 are allowed

- JWT auth (step 1, no Google yet): `AddAuthentication` + `AddJwtBearer` checks issuer, audience and the HS256 key
  (`Jwt:Issuer`/`Jwt:Audience` in `appsettings.json`, `Jwt:Key` in user-secrets as base64, the app stops at startup with a
  clear message if one is missing), `MapInboundClaims = false` so `sub` stays `sub`, `UseAuthentication` then
  `UseAuthorization`, and a fallback policy so every endpoint needs a logged-in user
- `POST /dev/token/{userId}`: only exists in Development, `AllowAnonymous`, returns a 1-hour token for any user id
- Every endpoint takes a `ClaimsPrincipal` and reads `currentUserId` with `GetUserId()` (`ClaimsPrincipalExtensions`).
  Tested: no token gives `401`, user 2 only sees their own groups and gets `404` for group 2
- Bruno: bearer auth set on the collection as `{{token}}`, from a secret variable in the `Local` environment (not in git)
- Google sign-in: Google Cloud project with a Web client (redirect URI for the OAuth Playground, my account as test user).
  `Google:ClientId` in `appsettings.json` (public; the client secret is only used by the Playground, never by the server).
  `POST /auth/google` (`AllowAnonymous`) validates the ID token with `GoogleJsonWebSignature.ValidateAsync`
  (`Audience` = my client ID, `401` on `InvalidJwtException`), finds the user by `GoogleSub` or creates them
  (`Name` = Google name or email) and returns my own JWT from the shared `CreateToken` helper
- `users.google_sub`: nullable (existing users have none), unique index (Postgres allows many NULLs), migration `AddGoogleSub`.
  User 1 (Adrián) is linked to my Google account
- Testing without Flutter: OAuth Playground with my own credentials and scopes `openid email profile` gives a real ID token;
  Bruno sends it from the secret `googleIdToken` variable (`AuthGoogle` request)
- Security fix: pinned `Microsoft.Bcl.Cryptography` 10.0.16 (a transitive dependency of the JWT package had a known
  vulnerability), updated .NET to 10.0.16 and removed the old 10.x SDKs and runtimes
- Split `Program.cs`: it only has setup now. Endpoints are extension methods on `IEndpointRouteBuilder` (`MapMeEndpoints`...),
  in folders by feature (`Auth/`, `Groups/`, `Invites/`, `Me/`), all in the `Api` namespace. `CreateToken` moved to
  `TokenService`, registered as a singleton. Bruno requests are in folders too
- Privacy fix: `GET /groups/{id}` returned whole `User` rows, so members could see each other's `googleSub`. It now returns
  `GroupUserResponse` (id and name), sorted by name
- `invites` table (primary key `token`, `group_id`, `expires_at`; deleted with the group), migration `AddInvites`
- `POST /groups/{groupId}/invites` (members only, random 32-character token, lasts 7 days, can be used by several people) and
  `POST /invites/{token}/accept` (`404` if it doesn't exist or has expired, `200` even if already a member).
  They replace `POST /groups/{groupId}/members`, which is gone
- `DELETE /groups/{groupId}/members/me`: leaves a group (`204` even if I wasn't in it); when the last member leaves, the group
  is deleted, and its invites with it
- CORS in `Program.cs`: `AddCors` with a default policy for `http://localhost:8080`, and `UseCors` before `UseAuthentication`,
  so preflights (which carry no token) get an answer instead of a `401`
- `client/`: Flutter app for Android, iOS and web, written by Claude and explained piece by piece. App ID
  `dev.ajproductions.friend_plans` (`dev.ajproductions.friendPlans` on iOS). `ApiClient` is the only class that knows about URLs,
  the token and JSON. Login with the dev token (temporary) and the list of my groups
- Schedule editor in the client: loads and saves `/me/schedule`, 7 days by 24 hours opening at 08:00, tap to switch an hour,
  drag to paint a block (a finger has to hold first, a mouse doesn't), Save button, and a warning when leaving with unsaved changes
- Look of the app: chose "Warm and friendly" from three mockups (https://claude.ai/artifact/Txnrr3rkQXSwf6RfjJh96h). Colours, fonts
  and button shapes are in `client/lib/theme.dart`, and screens ask the theme for them. Fredoka and Nunito are bundled in
  `client/assets/fonts`. The grid draws consecutive free hours as one block (`freeBlocks`), and the groups screen has a card per
  group and a preview of my week that opens the editor
- `GET /groups` and `POST /groups` return `GroupResponse` (id, name and `memberCount`), counted in the same SQL query
- Groups in the client: create one, open it and see its members, invite (copies a message with the code), join by pasting the
  message or only the code (`findInviteCode`), and leave (warns the last member that the group is deleted). The whole flow works
  in Chrome against the local API with two users
- `POST /groups` answers `400` if the name is missing, empty or only spaces (`CreateGroupRequest.IsValid`)
- 46 client tests with a fake server (`flutter test`, from `client/`)

## Next
Weeks 7-8, Flutter client against the local API (Claude writes the client in small pieces, I write the backend with hints):
- Step 4 (backend, me), started. Goal: the API also sends how many people are free at each hour of the week, so the app can colour
  the heatmap. `CountFreeForWeek` is written but has no test yet
  - Next: a test for it (Dani and Uri, Friday at 20:00 gives 2)
  - Then use it inside `FindBestWindows`, which repeats the same loop
  - Then the endpoint: send the counts, and who hasn't filled in their schedule
- Step 5: heatmap and best slots
- Step 6: Google sign-in on each platform (backend, me: `Audience` with every client ID)
- Step 7: share to WhatsApp as an image

## Open problems / questions
- "Today" in `GET /me/exceptions` is the server's date; it should use the group's timezone once deployed
- `People` only says how many, not who: the 2 people free at 19 may not be the same 2 as at 21
- An overnight range (22 to 2) has to be split into two days by whoever calls `FromHours`, which rejects it.
  A plan that crosses midnight also comes out as two windows, one per day
- Movies API, optional: validate requests (a missing `lengthMinutes` is saved as 0) and return `409` instead of `500`
  when deleting a movie that has box office data
- Delete the local branch `backup/before-trailer-rewrite` (left over from the commit rewrite)
- Write a README note on how AI is used in this project (in my own words). The repo is public now, and so is `CLAUDE.md`
- Decide whether to change the CLAUDE.md "no implementation code" rule: framework setup and wiring shown as exact code
  that I type in, app logic in hints mode (that's how step 1 of auth was done)
- Users created before Google sign-in (Capa, user 2) get a new empty user on their first Google login; link them by hand
  (`UPDATE users SET google_sub = ...`) if their data matters
- Accepting the same invite twice at the same moment could still give a `500`: both requests can pass the "already a member"
  check before either one saves (the primary key prevents a duplicate)
- If the last two members leave at the same moment, each can see the other as still there, and the group stays with no members
- An invite can't be cancelled: a leaked link works until it expires
- Each press of Invite saves a new row in `invites`, and expired ones are never deleted
- The invite message has a code to paste. Replace it with a real link after the deploy (week 9)
- The endpoints have no automated tests, only manual ones in Bruno (`tests/Api.Tests` is planned but doesn't exist)
- The Bruno `MeEndpoints` requests all have `seq: 1`, so the runner's order isn't fixed
- Two first logins at the same moment for the same Google account would both try to insert, and the second gets a `500`
  from the unique index (no duplicate, but an ugly error)
- The Flutter apps (Android, iOS, web) will each have their own Google client ID: `Audience` needs all of them
- `01_movies.sql` can no longer be rerun on its own: `boxoffice` references `movies`, so drop `boxoffice` first (drop in reverse dependency order)
- The CORS origin (`http://localhost:8080`) is hardcoded: move it to configuration before deploying (week 9)
- The client has only been run in Chrome, not on Android or iOS. A real phone also needs the API to listen on the network,
  not only on `localhost`
- The schedule grid doesn't scroll while painting, so a block can only include the hours on screen
- The app is always light. A dark version of the warm theme, following the phone's setting, waits until the heatmap exists.
  A theme selector was considered and left out for now
- Closing or reloading the browser tab loses unsaved schedule changes without a warning

## Session log
<!-- One line per session: date, what you did -->
- 2026-11-25: Environment setup (Postgres confirmed running, Bruno installed). Tutor session: server vs client, separate practice database, snake_case naming, Bruno basics, reading 4xx vs 5xx errors.
- 2026-11-26: Tutor session. Created the `movies` table and seed data, finished SQLBolt lesson 1. Topics: declarative SQL and the query planner, indexes and EXPLAIN, NOT NULL by default, primary keys and why ids exist, identity columns (BY DEFAULT vs ALWAYS), sequences and id gaps, rerunnable scripts vs migrations, reading psql prompts and errors, avoiding SELECT * in app code. Also: renamed master to main and pushed to GitHub, set the rule for co-author trailers.
- 2026-12-09: Tutor session, SQLBolt lesson 2 parts 1-2. Topics: WHERE filters rows vs SELECT trims columns, logical order (FROM → WHERE → SELECT), comparison operators, AND/OR precedence (always parenthesize mixes), BETWEEN (inclusive) and IN, NULL and three-valued logic, IS NULL / IS NOT NULL, IS DISTINCT FROM, NOT NULL by default (nullable only when NULL has a domain meaning). Started part 3: half-open time ranges.
- 2026-12-10: Finished lesson 2 tutor part 3 (half-open time ranges, why `BETWEEN` is wrong for timestamps, overlap check for two slots: `a_start < b_end AND b_start < a_end`, a known pattern to look up). Wrote SQLBolt lesson 2 exercises. Learned to run SQL from the terminal: `psql -c`, interactive `psql`, `\i` to run a file, `\d` to describe a table.
- 2026-12-11: SQLBolt lessons 3-6. Topics: text filters (`=`, `LIKE`, `%`/`_`, `ILIKE`), single vs double quotes, `ORDER BY`/`DESC`/`DISTINCT`/`LIMIT`/`OFFSET` (redid the hardcoded lesson 2 exercise), clause order, why data is split into tables (one-to-many, no duplication, optional data), foreign keys with `REFERENCES` and why they block `DROP TABLE`, `JOIN ... ON`, tie-breaking in `ORDER BY`. Habits: select only needed columns, sanity-check results before saying done. Fixed IntelliSense by reconnecting the editor to the database.
- 2026-12-12: SQLBolt lessons 7-12. Topics: `LEFT JOIN` vs `INNER JOIN`, the `LEFT JOIN` + `IS NULL` pattern ("find the ones without X", e.g. members without a schedule), only join when you need the other table's columns, create/drop order with foreign keys, expressions and `AS`, integer division, `ROUND`/`TRUNC`, aggregates, `GROUP BY` and its SELECT rule, `WHERE` vs `HAVING`, full execution order. Watch out for: "at least N" means `>=`, not `>`.
- 2026-12-12 (second session): SQLBolt lessons 13-18, course finished. Topics: `INSERT ... RETURNING`, `UPDATE`/`DELETE` and the missing-`WHERE` danger, delete order with foreign keys, transactions (`BEGIN`/`COMMIT`/`ROLLBACK`), `ALTER TABLE` and why a new `NOT NULL` column needs a `DEFAULT`. To remember: when counting with a `LEFT JOIN`, count a column from the right table, not `COUNT(*)`, or empty groups show 1.
- 2026-12-12 (third session): Started week 2. Decided to build a Movies API by hand instead of redoing ContosoPizza (already read it; it uses controllers, my app will use Minimal APIs). Topics: endpoints and lambdas, JSON and camelCase, records, route parameters, 404 vs 500, ids vs list positions, request body, separate request record so the server picks the id, `201 Created` + `Location`, `204`, nullable types (`Movie?`), `FindIndex` vs `IndexOf`, `dotnet watch --no-hot-reload`, Bruno collections.
- 2026-12-13: Movies API step 3, moved from the in-memory list to EF Core + Postgres. Topics: NuGet packages and matching the major version to .NET (10 with 10), `DbContext`/`DbSet`, connection strings (never commit one with a password), dependency injection, `async`/`await`, snake_case naming convention, reading the SQL EF Core logs, filtering in the database, `Add`/`Update`/`Remove` + `SaveChangesAsync`, `AnyAsync`, foreign key errors on delete, `409 Conflict`. Bug to remember: `PUT` returned `200` without saving because `SaveChangesAsync` was missing.
- 2026-12-13 (second session): Started week 3, availability algorithm for one day. Topics: solution files and class libraries, xUnit (`[Fact]`, `[Theory]` + `[InlineData]`, `Assert.Throws`), test-first loop, when a test is worth writing, refactoring with tests, bitmasks (`<<`, `|`, `&`) and why store a day as one `int`, rejecting invalid input instead of failing silently, records compare by value. Bugs to remember: `x = x++` leaves `x` unchanged; a window still open when the loop ends has to be closed after it.
- 2026-12-13 (third session): Availability algorithm for the whole week. Topics: a window's people is its lowest count, LINQ sorting (`OrderByDescending`, `ThenByDescending`, like `ORDER BY a DESC, b DESC`), `DateOnly` vs `DayOfWeek`, `AddDays`, dictionaries and `ContainsKey`, `AddRange`, adding a field and letting compiler errors and tests guide the change, building the week by reusing the one-day methods. To remember: call the method that already does the job (`ForDate`) instead of repeating its logic; test data where the first value is already the lowest hides bugs. Also added exceptions for specific dates: optional record properties with `{ get; init; }`, and `FindBestWindows` got them without changes because it uses `ForDate`.
- 2026-12-14: Polished the public repo: README, MIT license, GitHub description and topics. No backend code. Topics: what the MIT license allows, and that without a license people have no general permission to reuse the code.
- 2026-12-14: Started weeks 4-5. Created `Api` and `Infrastructure`, and finished `/me/schedule`. Topics: what "depends on" means and why `Domain` depends on nothing, table design (one row per week vs one per day), one column as primary and foreign key, `OnModelCreating`, migrations (`add` writes the file, `database update` runs it, `remove` only before running it), `ON DELETE CASCADE`, `??`, static factory methods, separate request record so nobody can send a `userId`, `Add` vs `Update`, validating with `400`, `All`. To remember: run with `dotnet watch --no-hot-reload --project src/Api`; the first `database update` prints a connection error because the database doesn't exist yet.
- 2026-12-15: Schedule exceptions. Topics: primary keys made of two columns, `WithMany` vs `WithOne` (and `HasForeignKey` without the type), EF Core compares with the model snapshot, not the database, idempotent `PUT` and `DELETE`, `await` instead of `.Result`, `Where`/`OrderBy`/`ToListAsync` run as SQL, join tables for many-to-many. To remember: a `200`/`204` only means nothing crashed; `SaveChangesAsync` was missing again, found by checking the table with `psql`.
- 2026-12-16: Groups and the availability endpoint, weeks 4-5 done. Topics: join tables vs lists in a column (one value per cell), foreign key lines read as "`X` must be a real `Y`", getting a new id after `SaveChangesAsync`, transactions in C# (`BeginTransactionAsync`, `CommitAsync`, undo if not committed), `Where` + `Any` for "rows that have a link to me", `404` instead of `403` so strangers can't tell which groups exist (also: same message for both cases), `409 Conflict`, where parameters come from (route, query string, body), `Select`, `Contains` (SQL `IN`), `ToDictionary`, N+1 queries. To remember: a missing `return` gives an empty `200`; test data needs a second user to catch filters that are too loose.
- 2026-12-22: Week 6, auth tutor session (parts 1-4, no code). Topics: authentication vs authorization, `401` (unauthenticated, logging in would fix it) vs `403` vs `404` to hide that a group exists, anything the client sends can be faked (`X-User-Id` header), bearer tokens, sessions (stateful, easy to cancel) vs signed tokens (stateless, valid until they expire, so short-lived), JWT parts (header, payload, signature), encoded not encrypted, standard claims (`sub`, `exp`, `iat`, `iss`, `aud`), HS256 (one shared secret) vs RS256 (private key signs, public key verifies), Google sign-in flow (verify Google's ID token, find or create the user by Google `sub`, sign our own JWT). To remember: only put data in a token that doesn't change during its lifetime (not group ids); a leaked signing secret lets anyone forge tokens for any user, and deleting it from git isn't enough, it has to be replaced.
- 2026-12-23: Auth tutor, parts 4-5 (no code). Redid Google sign-in step by step after getting lost: what's in Google's ID token, client ID, the four checks (signature protects the fields but doesn't judge them; `iss`; `exp`; `aud` stops a token another app received), find or create the user by `sub` (emails change and get reused), why issue my own JWT. Part 5: Google's token is checked once in `POST /auth/google`, my JWT on every request by middleware; middleware is a function with `next` (saw a toy `app.Use` example), authentication only labels the request, authorization returns `401`, order matters; secure by default with a fallback policy; secret key in user-secrets/env vars, never in the repo; claims and `ClaimsPrincipal`. Also: Minimal APIs vs controllers, lambdas. Changed CLAUDE.md so tutor mode allows generic example code.
- 2026-12-23 (second session): Built JWT auth step 1 in hints mode. Topics: transitive dependencies and pinning a patched version (NuGet vulnerability warning, prerelease vs stable), uninstalling old .NET versions, user-secrets, reading configuration with `builder.Configuration["Section:Key"]`, fail fast with `?? throw`, base64 back to bytes, object initializers, `AddAuthorizationBuilder().SetFallbackPolicy`, a dev-only endpoint with `IsDevelopment()`, creating a token with `SecurityTokenDescriptor` + `JsonWebTokenHandler`, claims and `ClaimsPrincipal`, `MapInboundClaims`, extension methods, Bruno environments with secret variables. To remember: a token pasted with its quotes gives `401`; with the fallback policy an unknown route gives `401` without a token and `404` with one; expiry has 5 minutes of tolerance by default (`ClockSkew`); the middleware checks "logged in", the endpoint checks "can this user see this thing".
- 2026-12-23 (third session): Google sign-in. Topics: Google Cloud project, client ID vs client secret (the ID is public, the server never needs the secret), test users while the app is in testing, OAuth Playground with my own credentials, scopes (`openid` gives the ID token), checking a token on jwt.io, `Google.Apis.Auth` (`ValidateAsync` checks signature, `iss`, `exp`, and `aud` through `Audience`), a nullable column for existing rows, unique index with many NULLs, local functions to share code in `Program.cs`, find or create. To remember: a Google ID token has my name and email, so it goes in a secret Bruno variable, never in a committed file; never copy a placeholder literally (a `<your googleSub>` UPDATE created a second me as user 3, fixed with `\gset` + delete + update in a transaction); the unique index is the last line of defense when code has bugs.
- 2026-12-24: Split `Program.cs` and built the invite links, in hints mode. Topics: endpoint files with extension methods on `IEndpointRouteBuilder`, comments explain why and not what, folders by feature, `git mv` in its own commit, response records instead of database entities (`Select` into a record only reads the columns it needs), sharing one object through dependency injection (`AddSingleton`, asked for as a parameter), `RandomNumberGenerator` for secrets, expiration dates in UTC, cascade deletes, `FirstAsync` vs `FirstOrDefaultAsync`, idempotent requests and why they make retries safe. To remember: one `SaveChangesAsync` is already all or nothing, two that must succeed together need a transaction; a `204` from an idempotent delete doesn't prove anything was deleted, so check the table (it happened twice today); say date comparisons out loud (`ExpiresAt > UtcNow` rejected the valid invites).
- 2026-12-26: Started the Flutter client, steps 1 and 2. I wrote the CORS setup in hints mode, Claude wrote the client. Topics: same-origin policy (the browser hides the answer, the server still handles the request), CORS as the server's exception to it, preflight (`OPTIONS`, sent first for `PUT`/`DELETE`, an `Authorization` header or a JSON body, and never with the token), middleware order, why Bruno and the phone apps don't need CORS and why it doesn't replace the login, `10.0.2.2` in the Android emulator. Flutter: widgets, `setState` and `build()`, `Future` and `FutureBuilder`, `mounted`, `fromJson`/`toJson`, `Navigator` (`push`/`pop`), data goes down and events go up, `^` to switch a bit, changed copies instead of changing the original. Also looked for a calendar package on pub.dev: none fits a free/busy week without dates. To remember: `==` on a normal Dart class compares objects, not their contents (the unsaved changes warning appeared with nothing changed); Claude has to go in small pieces so I don't lose ownership of the client.
- 2026-12-26 (second session): Visuals. Claude made three mockups and wrote the theme, the new grid and the groups screen in small pieces; I added `memberCount` to `GET /groups` and `POST /groups` in hints mode. Topics: `Count` inside a `Select` becomes one SQL query (loading the groups and counting in a loop would be 10 + 1 queries for 10 groups), returning the same shape from `POST` and `GET`, removing `using` lines the editor adds. Flutter: `ThemeData` and colours by job (`primary`, `surface`...), so changing a colour only touches `theme.dart`, `Stack` for layers, `IgnorePointer` (like turning off Raycast Target), `StatelessWidget` vs `StatefulWidget`, `await` on `push` to reload when coming back. Also: `freeBlocks` is the same algorithm as my `FindWindows`, including the block still open at the end of the day.
- 2026-12-26 (third session): Client step 3, groups. Claude wrote the client in small pieces; I added the name check to `POST /groups` in hints mode. Topics: validating in the app (to help the user) and in the API (to protect the data), checking before starting a transaction, one class per response (`Group` and `GroupDetails`), a list inside a JSON object, dates as text in JSON and in UTC (`toLocal()` to show them), `Clipboard`, regular expressions to find the code, `204` has no body to decode, dialogs and screens that give a result back with `pop(value)`. To remember: a `POST` inside `build()` would create data again on every redraw.
- 2026-12-26 (fourth session): Started client step 4 in hints mode. Wrote `CountFreeForWeek`, which calls `CountFree` for each of the 7 days and keeps the counts. Stopped before its test.
