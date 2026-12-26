const PROJECT = "block-defff";
const KEYS = "https://www.googleapis.com/service_accounts/v1/jwk/securetoken@system.gserviceaccount.com";
const CORS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "Authorization, Content-Type",
  "Access-Control-Allow-Methods": "GET, POST, DELETE, OPTIONS",
};
const reply = (data, status = 200) => Response.json(data, { status, headers: CORS });
const bytes = (s) => Uint8Array.from(atob(s.replace(/-/g, "+").replace(/_/g, "/")), (c) => c.charCodeAt(0));
const json = (s) => JSON.parse(new TextDecoder().decode(bytes(s)));

// Returns the player's uid only for a valid Firebase ID token
async function verify(request) {
  try {
    const [head, body, sign] = (request.headers.get("Authorization") || "").slice(7).split(".");
    const { kid, alg } = json(head);
    const claims = json(body);
    const now = Date.now() / 1000;
    if (alg !== "RS256" || claims.aud !== PROJECT || claims.iss !== "https://securetoken.google.com/" + PROJECT) return null;
    if (!claims.sub || claims.exp < now || claims.iat > now + 60) return null;
    const { keys } = await (await fetch(KEYS, { cf: { cacheTtl: 3600 } })).json();
    const jwk = keys.find((k) => k.kid === kid);
    const key = await crypto.subtle.importKey("jwk", jwk, { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" }, false, ["verify"]);
    const ok = await crypto.subtle.verify("RSASSA-PKCS1-v1_5", key, bytes(sign), new TextEncoder().encode(head + "." + body));
    return ok ? claims.sub : null;
  } catch {
    return null;
  }
}

export default {
  async fetch(request, env) {
    if (request.method === "OPTIONS") return new Response(null, { headers: CORS });
    const uid = await verify(request);
    if (!uid) return reply({ error: "login" }, 401);
    const url = new URL(request.url);
    const route = request.method + " " + url.pathname;
    const body = request.method === "POST" ? await request.json().catch(() => ({})) || {} : {};
    const db = (sql, ...args) => env.DB.prepare(sql).bind(...args);

    if (route === "POST /me") {
      const name = String(body.name || "").trim().slice(0, 20);
      if (!name) return reply({ error: "name" }, 400);
      const photo = String(body.photo || "").startsWith("https://") ? String(body.photo).slice(0, 500) : "";
      const best = Math.max(0, Math.min(10000000, Math.floor(Number(body.best) || 0)));
      await db("INSERT INTO users (uid, name, photo, best) VALUES (?1, ?2, ?3, ?4) ON CONFLICT(uid) DO UPDATE SET name = ?2, photo = ?3, best = MAX(best, ?4)", uid, name, photo, best).run();
      return reply(await db("SELECT * FROM users WHERE uid = ?", uid).first());
    }
    if (route === "DELETE /me") {
      await env.DB.batch([
        db("DELETE FROM friends WHERE from_uid = ?1 OR to_uid = ?1", uid),
        db("DELETE FROM users WHERE uid = ?1", uid),
      ]);
      return reply({ ok: true });
    }
    if (route === "GET /search") {
      const q = (url.searchParams.get("q") || "").trim().slice(0, 20).replace(/[%_\\]/g, "");
      if (q.length < 2) return reply([]);
      const found = await db("SELECT uid, name, photo, best FROM users WHERE name LIKE ? AND uid != ? LIMIT 20", q + "%", uid).all();
      return reply(found.results);
    }
    if (route === "GET /friends") {
      const list = await db(`SELECT u.uid, u.name, u.photo, u.best,
          CASE WHEN f.status = 'accepted' THEN 'friend' WHEN f.from_uid = ?1 THEN 'sent' ELSE 'received' END AS state
        FROM friends f JOIN users u ON u.uid = CASE WHEN f.from_uid = ?1 THEN f.to_uid ELSE f.from_uid END
        WHERE f.from_uid = ?1 OR f.to_uid = ?1 ORDER BY u.best DESC`, uid).all();
      return reply(list.results);
    }

    const other = String(body.uid || "");
    if (!other || other === uid) return reply({ error: "not found" }, 404);
    if (route === "POST /friends/add") {
      const users = await db("SELECT COUNT(*) AS n FROM users WHERE uid IN (?, ?)", uid, other).first();
      if (users.n !== 2) return reply({ error: "not found" }, 404);
      // If they already asked me, adding them accepts the request
      const back = await db("UPDATE friends SET status = 'accepted' WHERE from_uid = ? AND to_uid = ?", other, uid).run();
      if (!back.meta.changes) await db("INSERT OR IGNORE INTO friends (from_uid, to_uid) VALUES (?, ?)", uid, other).run();
      return reply({ ok: true });
    }
    if (route === "POST /friends/remove") {
      await db("DELETE FROM friends WHERE (from_uid = ?1 AND to_uid = ?2) OR (from_uid = ?2 AND to_uid = ?1)", uid, other).run();
      return reply({ ok: true });
    }
    return reply({ error: "not found" }, 404);
  },
};
