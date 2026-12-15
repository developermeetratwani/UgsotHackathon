import { exports } from "cloudflare:workers";
import { expect, it } from "vite-plus/test";

it("serves /api/health, auth signup/login, session validation, and /auth HTML", async () => {
	const healthRes = await exports.default.fetch("https://example.com/api/health");
	expect(healthRes.status).toBe(200);
	const health = (await healthRes.json()) as { ok: boolean; database: string };
	expect(health.ok).toBe(true);
	expect(health.database).toBe("Cloudflare Workers KV");

	const signupRes = await exports.default.fetch("https://example.com/api/auth/signup", {
		method: "POST",
		headers: { "Content-Type": "application/json" },
		body: JSON.stringify({
			name: "Riya Verma",
			email: "riya@example.com",
			password: "password123",
			role: "Student",
			studentClass: "Class 10",
			boardOrExam: "CBSE",
		}),
	});
	expect(signupRes.status).toBe(201);

	const loginRes = await exports.default.fetch("https://example.com/api/auth/login", {
		method: "POST",
		headers: { "Content-Type": "application/json" },
		body: JSON.stringify({ email: "riya@example.com", password: "password123" }),
	});
	expect(loginRes.status).toBe(200);

	const badDateRes = await exports.default.fetch("https://example.com/api/sessions", {
		method: "POST",
		headers: {
			"Content-Type": "application/json",
			"X-Workspace-Id": "ws_cf_test_1",
		},
		body: JSON.stringify({
			date: "2026-02-30",
			subject: "Science",
			minutes: 30,
			confidence: 4,
		}),
	});
	expect(badDateRes.status).toBe(400);

	const authHtml = await exports.default.fetch("https://example.com/auth");
	expect(authHtml.status).toBe(200);
	expect(await authHtml.text()).toContain("Create Account");

	const signupPage = await exports.default.fetch("https://example.com/signup");
	expect(signupPage.status).toBe(200);
	expect(await signupPage.text()).toContain("let mode = 'signup'");

	const loginPage = await exports.default.fetch("https://example.com/login");
	expect(loginPage.status).toBe(200);
	expect(await loginPage.text()).toContain("let mode = 'login'");

	const dlPage = await exports.default.fetch("https://example.com/download");
	expect(dlPage.status).toBe(200);
	expect(await dlPage.text()).toContain("/downloads/studysprint.apk");
});
