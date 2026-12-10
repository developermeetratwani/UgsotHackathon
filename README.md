# IAIB 2026 Hackathon — All Three Problem Statements

This workspace contains three complete, standalone, mobile-friendly web applications built for **IAIB 2026**. Each directory is an independent Vite + React + TypeScript project that stores all data locally in the browser (`localStorage`), requires **no login or backend server**, and passes all six mandatory features (**F1–F6**) plus optional bonus features.

## Projects

| Folder | Problem Statement | Core Focus | Default Sample Scenario |
| :--- | :--- | :--- | :--- |
| [`studysprint/`](./studysprint) | **StudySprint — Smart Study Planner** | Log study sessions, monitor confidence & neglected subjects, track weekly study hours | Riya (10 hrs/week goal) |
| [`fitstreak/`](./fitstreak) | **FitStreak — Fitness and Activity Tracker** | Log physical activities, track active days & post-workout energy, hit weekly active minutes | Arjun (300 mins/week goal) |
| [`moneywise/`](./moneywise) | **MoneyWise — Pocket Money and Savings Tracker** | Log income/expenses in ₹, analyze category spend, calculate daily savings to reach a dated target | Kabir (₹2,000 goal) |

## Quick Start (Any Project)

```bash
cd studysprint   # or fitstreak / moneywise
npm install
npm run dev      # Start local dev server
npm test         # Run unit tests (Vitest)
npm run build    # Build static dist/ for deployment
```

## Deploying as Separate Public Repos

Each folder is completely self-contained and configured with `base: './'` in `vite.config.ts` so the static `dist/` build works on root domains (Vercel, Netlify, Cloudflare Pages) as well as subpath hosting (GitHub Pages).

1. Pick the project folder you want to submit (`studysprint`, `fitstreak`, or `moneywise`).
2. Initialize a public GitHub repository inside that folder and push its contents.
3. Deploy the folder with Vercel, Netlify, Cloudflare Pages, or GitHub Pages (`.github/workflows/deploy.yml` is included in each project).
4. Open the live URL in a Private/Incognito window to confirm zero login prompts and persistence across browser refreshes.
5. Keep the deployed site live until **27 December 2026** and record your 2–3 minute explanation video.
