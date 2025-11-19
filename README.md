# TraceForge

A desktop-first Flutter client that lets internal reps generate and browse security-focused documentation for any local Git repository. The UI now consumes a thin services layer (`TraceForgeApi`, `RepoDiscoveryService`) so the app can be shipped as a standalone tool while still targeting self-hosted backends.

## Project Overview
- **Tech stack:** Flutter (Material 3 styling), `http` for backend calls, `path_provider` for saving generated Markdown.
- **App structure:** `lib/app` (bootstrap), `lib/screens` (Home, Generator, Doc viewer), `lib/services` (API + repo discovery), `lib/widgets` (shared scaffold), `lib/models` (data classes).
- **Backend contract:** The client expects a REST service exposing `GET /getList`, `POST /getMarkDown`, and `POST /generateMarkDown/`. Requests are sent to `TRACEFORGE_API_BASE_URL` (defaults to `http://localhost:8080`).
- **Access controls:** Before Surfacing repos, the generator screen verifies that directories are readable and lets users specify their own scan root, avoiding any hard-coded paths.

## Recent Development Highlights
- Completed the MVP “Open” flow and defined the goal of decoupling UI/business logic for a GitHub-friendly release.
- Refreshed the home route UI to match the neon cyber theme while wiring up repo path selection.
- Shared the app bar across routes and addressed backend serialization issues.
- Split the experience into Home and Make Documentation screens to isolate workflows.
- Enabled sending repository paths to the backend without locking onto a single `.git` directory.
- Added dropdown-based repo discovery with recursive `.git` scanning and access checks.

## Backend Setup
You plan to publish the backend separately on GitHub. Once it is available:
1. Clone the backend repo and follow its README to configure data sources and credentials.
2. Run the backend locally (the Flutter client assumes `http://localhost:8080` unless you override it).
3. If you deploy the backend elsewhere, pass the URL via Dart defines, e.g.:
   ```bash
   flutter run --dart-define TRACEFORGE_API_BASE_URL=https://your-hosted-backend
   ```

## Running the Flutter Client
1. **Install dependencies**
   ```bash
   flutter pub get
   ```
2. **Configure backend URL (optional)**  
   Export `TRACEFORGE_API_BASE_URL` as a Dart define when running or build with the default `localhost:8080`.
3. **Launch the app**
   ```bash
   flutter run
   ```
4. **Generate docs**
   - Navigate to “Make Documentation”.
   - Enter the directory root you want to scan (default is your `$HOME`).
   - Click “SCAN” to enumerate accessible Git repos.
   - Select a repo, hit “Generate Documentation”, then optionally save the Markdown file.
5. **Review docs**
   - From Home, press “Fetch Documentation Files”.
   - Open any repo entry to view its markdown in-app.

## Notes for Reps
- Only repositories that the current OS user can access will be shown.
- All documentation requests hit your locally running backend; ensure VPN or firewall rules allow `localhost:8080`.
- Saved Markdown files default to your platform’s application documents directory (`markdown.md`).

## Next Steps
- Publish the backend repository and link it here.
- Add authentication/authorization once the backend is ready for multi-user deployments.
- Expand testing (widget + integration) before tagging the GitHub release.
# traceforge

