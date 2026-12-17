<div align="center">
  <img src="assets/images/logo.jpg" alt="StudySprint Logo" width="108" height="108" style="border-radius: 22px;" />
  <h1>StudySprint</h1>
  <p><strong>Offline-First Study Planner, AI Topic Coach, Native Android APK Shield &amp; Chrome MV3 Extension</strong></p>
  <p>
    <a href="https://studysprint.developermeetratwani.workers.dev">Live Web App</a> &bull;
    <a href="https://studysprint.developermeetratwani.workers.dev/download">Android APK (v1.0.6+7)</a> &bull;
    <a href="../README.md">Complete Architecture, MVP List &amp; Diagrams (Root README.md)</a>
  </p>
</div>

---

For the complete MVP &amp; extended features list, senior-level system architecture Mermaid diagrams, REST/KV data contracts, ATS competency matrix, and verified test results, see the root [`README.md`](../README.md).

## Developer Quickstart

```bash
# 1. Flutter tests & static analysis
cd studysprint
flutter pub get
flutter analyze
flutter test

# 2. Build Android APK & Flutter Web
flutter build apk --release
flutter build web --release

# 3. Express 5 backend tests & local server
cd server && npm install && npm test && npm start

# 4. Cloudflare Worker typecheck, workerd tests & cf deploy
cd ../cloudflare && npm install && npm run typecheck && npm test && npm run deploy
```
