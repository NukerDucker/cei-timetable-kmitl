# CEI Schedule

Timetables and a personal plan builder for KMITL Computer Engineering International (CEI) students.

The registrar's timetable page is built for browsing, not for planning a semester. CEI students re-enter courses into spreadsheets to check for clashes, count credits against the 22-credit limit, and keep track of exam dates. CEI Schedule pulls the registrar's published data, renders it as a readable weekly grid, and lets you build one personal timetable per term with live conflict detection — entirely in the browser.

## Live demo

<https://cei-schedule.netlify.app> — start at the [1st-year week view](https://cei-schedule.netlify.app/#/2569-1/y1/week).

## Screenshots

![CEI Schedule week view in light appearance](app/public/og-image.png)
![CEI Schedule week view in dark appearance](docs/screenshots/week-dark.png)

## Run locally

Requires Node 22 (see `.nvmrc`; `nvm use` picks it up).

```sh
git clone https://github.com/NukerDucker/cei-timetable-kmitl.git
cd cei-timetable-kmitl
npm --prefix app ci
npm --prefix app run dev
```

Open <http://localhost:5174>. No environment variables or secrets are needed. The dev server proxies `/kmitl/api` to the KMITL registrar so live data works locally.

## Features

- **Week** — the cohort's weekly grid with course blocks, Lab/TA badges, a Lunch row, and a category/conflict legend.
- **Courses** — browse course cards; search by course, code, lecturer, or room.
- **Exams** — the cohort's midterm/final schedule with rooms.
- **Plan** — build one personal timetable per term, add courses with filters, mark lab entries as TA, see conflicts marked red, and track credits against the 22-credit limit.
- **Gen Ed** — add general-education offerings alongside the cohort's courses.
- **Download PNG** — export the plan timetable as an image.
- **Live sync** — shows whether data is live, cached (6-hour cache), or the offline snapshot when the registrar is unavailable.
- **Term/cohort tabs + theme** — switch between 1/2569 and 2/2569, 1st–4th year, with the view kept in the URL; light/dark theme persists.

Full list with user-visible names: [`docs/FEATURES.md`](docs/FEATURES.md).

## Verify and build

```sh
./verify.sh                  # tests + svelte-check + typecheck
npm --prefix app run build   # production build to app/dist
```

`verify.sh` runs the test suite and both check aliases; it does not build. Tests live beside the code in `app/src` (domain, state, and component tests).

## Deploy to Netlify

[`netlify.toml`](netlify.toml) is the configuration authority; the settings below mirror it.

1. Import this GitHub repository (or a fork) into Netlify.
2. Production branch: `main`.
3. Base directory: `app`.
4. Build command: `npm ci && npm run typecheck && npm test && npm run build`.
5. Publish directory: `dist` (relative to `app`).
6. Runtime: Node 22.

No application secrets or custom environment variables are required. `netlify.toml` forces an HTTP 200 rewrite of `/kmitl/api` to the KMITL registrar with CORS preflight handling — keep it.

**Deployment provenance is unverified from the repository alone.** The live site at `cei-schedule.netlify.app` is assumed to be linked to this repository's `main` via Netlify's Git integration; confirm the link, branch, and build settings in the Netlify dashboard.

## How it works

- **Stack** — Svelte 5 (runes) + TypeScript + Vite + Tailwind 4.
- **Data** — `/kmitl/api` → registrar JSON, cached for 6 hours in `localStorage` (`cei-live-v3-2569`); if both live fetch and cache fail, a curated snapshot (`src/domain/curated.ts`) keeps the timetable usable offline.
- **Plan state** — stored per device in `localStorage` (`cei-plan-v2`, `cei-gened-cache-v2`); nothing is sent anywhere.
- **Layout** — `app/` is the shipped Svelte app. The root-level static `index.html` is the legacy app and is not what Netlify deploys. Routing is hash-based (`#/2569-1/y1/week`).

### Limitations

- Registrar and Gen Ed data depend on KMITL's public endpoints being available; otherwise the app shows the cached or curated snapshot.
- The curated snapshot is as fresh as the last commit that updated it.
- Supported terms are 1/2569 and 2/2569 (1st–4th year cohorts).
- The offline snapshot allows the app to keep working after it loads, but the site is not installable for cold-start offline use.

## Project layout

```
app/                 Svelte application (dev, tests, build)
  src/domain/        pure data, filtering, conflict, export, time logic + tests
  src/state/         rune stores: terms, route, plan, gened
  src/lib/components/week, courses, exams, plan, shell, ui
docs/                design docs, ADRs, feature list
netlify.toml         production build + registrar proxy rewrite
verify.sh            one-command verification
```

Design system: [`DESIGN.md`](DESIGN.md). App-specific notes: [`app/README.md`](app/README.md).
