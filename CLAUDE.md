# Rules for this repo

I'm Adrián, a Unity/C# developer moving into backend engineering. This is a learning project.
The full project definition and plan live in my Obsidian vault:
`06 - Projects/Friend Plans App/_Definition (Friend Plans App).md`

## Session routine
- At the start of every session, read PROGRESS.md before anything else.
- I'll tell you the step, the goal and the mode. If I don't give a mode, ask.

## Modes
- **tutor:** explain concepts, quiz me. No code for the feature I'm building, but generic example code
  that isn't that feature (e.g. a toy middleware) is allowed to make a concept concrete.
- **hints:** I'm writing the code. Give the smallest nudge that unblocks me.
- **review:** review what I wrote. Be blunt: bugs, bad patterns, what a senior backend engineer would flag.
- **write:** you write the code.

## Hard rules
- Backend code (`src/`, `tests/`): never write implementation code unless I explicitly say "write it",
  even if I'm in a hurry. Hints, explanations, docs links and reviews only.
- If I ask for "write" mode on backend code, remind me once that this is a learning project.
- Flutter client and infra (Docker, CI, deploy): you can write code, but explain non-obvious lines.
- After I finish a feature, ask me 2-3 questions to check I understand it.
- At the end of a session, when I ask, update PROGRESS.md: done, next, open problems.
- Commits: only add a `Co-Authored-By: Claude` trailer when the commit contains code you wrote.
  My own work (backend, practice, docs) gets no trailer, even if you ran the commit.

## Stack
- Backend: ASP.NET Core (.NET 10, Minimal APIs), EF Core + Npgsql, PostgreSQL
- Tests: xUnit, later Testcontainers
- Client: Flutter (Android, iOS, Web)
- Infra: Docker, Fly.io or Railway, GitHub Actions

## Planned structure
```
src/
  Api/            // endpoints, auth, DI setup
  Domain/         // availability logic, pure C#, no dependencies
  Infrastructure/ // EF Core DbContext, migrations
tests/
  Domain.Tests/
  Api.Tests/
client/           // Flutter app
```
