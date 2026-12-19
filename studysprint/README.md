<div align="center">
  <img src="../docs/branding/studysprint-wordmark.svg" alt="StudySprint Brand Wordmark" width="540" />
  <br /><br />
  <p><strong>Offline-First Study Planner, AI Topic Coach, Native Android APK Shield &amp; Chrome MV3 Extension</strong></p>
  <p>
    <a href="https://studysprint.developermeetratwani.workers.dev">Live Web App</a> &bull;
    <a href="https://studysprint.developermeetratwani.workers.dev/download">Android APK (v1.0.6+7, 23.0 MB)</a> &bull;
    <a href="../README.md">Full Architecture, Diagrams, Exhaustive MVP Catalog &amp; MongoDB/KV Docs (Root README.md)</a>
  </p>
</div>

---

For the complete embedded visual SVG &amp; Mermaid architecture diagrams, exhaustive MVP and micro-feature inventory, 7 custom chart references, MongoDB/Workers KV database schemas, REST API specification, ATS competency matrix, and verified test results, see the root [`README.md`](../README.md).

## Developer Quickstart

```bash
# 1. Flutter static analysis & unit/widget/WCAG tests
cd studysprint
flutter pub get
flutter analyze
flutter test

# 2. Build Android Release APK & Flutter Web PWA
flutter build apk --release
flutter build web --release

# 3. Express 5 + MongoDB / Atomic JSON backend tests & server
cd server && npm install && npm test && npm start

# 4. Cloudflare Workers typecheck, workerd tests & cf deploy
cd ../cloudflare && npm install && npm run typecheck && npm test && npm run deploy
```
