<div align="center">
  <img src="assets/images/logo.jpg" alt="StudySprint Logo" width="110" height="110" style="border-radius: 22px;" />
  <h1>StudySprint</h1>
  <p><strong>Offline-First Study Planner, AI Topic Coach, Ambient Soundscapes &amp; Native Distraction Shield</strong></p>
  <p>
    <strong>Live Web App:</strong> <a href="https://studysprint.developermeetratwani.workers.dev">https://studysprint.developermeetratwani.workers.dev</a> &bull;
    <strong>Android APK (v1.0.4+5):</strong> <a href="https://studysprint.developermeetratwani.workers.dev/download">/download</a> &bull;
    <strong>Full Technical Architecture &amp; Diagrams:</strong> <a href="../README.md">Root README.md</a>
  </p>
</div>

---

For complete Mermaid system diagrams, function-by-function module documentation, API schemas, security notes, and verification tables, see the root [`README.md`](../README.md).

## Quick Developer Commands

```bash
# 1. Flutter tests & static analysis
cd studysprint
flutter pub get
flutter analyze
flutter test

# 2. Build Android release APK & Flutter Web
flutter build apk --release
flutter build web --release

# 3. Express 5 backend tests & local server
cd server && npm install && npm test && npm start

# 4. Cloudflare Worker typecheck, workerd tests & cf deploy
cd ../cloudflare && npm install && npm run typecheck && npm test && npm run deploy
```

See also [`prd.md`](./prd.md) and [`architecture.md`](./architecture.md).
