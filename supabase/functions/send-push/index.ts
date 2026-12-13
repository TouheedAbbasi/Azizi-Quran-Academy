// Supabase Edge Function: send-push
// Admin app calls this after saving a notification. Sends it to phones through Firebase (FCM v1).
// Secret needed: FIREBASE_SERVICE_ACCOUNT = the whole service-account JSON.
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const SA = JSON.parse(Deno.env.get("FIREBASE_SERVICE_ACCOUNT") ?? "{}");

function json(o: unknown, status = 200) {
  return new Response(JSON.stringify(o), { status, headers: { "Content-Type": "application/json" } });
}

function b64url(input: string | ArrayBuffer): string {
  const bytes = typeof input === "string" ? new TextEncoder().encode(input) : new Uint8Array(input);
  let s = "";
  bytes.forEach((b) => (s += String.fromCharCode(b)));
  return btoa(s).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}

async function accessToken(): Promise<string> {
  const now = Math.floor(Date.now() / 1000);
  const header = b64url(JSON.stringify({ alg: "RS256", typ: "JWT" }));
  const claim = b64url(JSON.stringify({
    iss: SA.client_email,
    scope: "https://www.googleapis.com/auth/firebase.messaging",
    aud: "https://oauth2.googleapis.com/token",
    iat: now,
    exp: now + 3600,
  }));
  const pem = String(SA.private_key).replace(/-----[^-]+-----/g, "").replace(/\s+/g, "");
  const der = Uint8Array.from(atob(pem), (c) => c.charCodeAt(0));
  const key = await crypto.subtle.importKey(
    "pkcs8", der, { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" }, false, ["sign"],
  );
  const sig = await crypto.subtle.sign("RSASSA-PKCS1-v1_5", key, new TextEncoder().encode(`${header}.${claim}`));
  const assertion = `${header}.${claim}.${b64url(sig)}`;
  const r = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({ grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer", assertion }),
  });
  const j = await r.json();
  if (!j.access_token) throw new Error("Google token error: " + JSON.stringify(j));
  return j.access_token as string;
}

Deno.serve(async (req) => {
  try {
    const db = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);

    // Only a logged-in admin may send.
    const jwt = (req.headers.get("Authorization") ?? "").replace(/^Bearer\s+/i, "");
    const { data: u } = await db.auth.getUser(jwt);
    if (!u?.user) return json({ error: "Not logged in" }, 401);
    const { data: prof } = await db.from("profiles").select("role,is_active").eq("id", u.user.id).single();
    if (!prof || prof.role !== "admin" || !prof.is_active) return json({ error: "Admins only" }, 403);

    const { title, body, audience } = await req.json();
    if (!title) return json({ error: "title is required" }, 400);

    let q = db.from("profiles").select("id").eq("is_active", true).eq("approval", "approved");
    if (audience === "students") q = q.eq("role", "student");
    else if (audience === "teachers") q = q.eq("role", "teacher");
    const { data: users } = await q;
    const ids = (users ?? []).map((x: { id: string }) => x.id);

    let tokens: string[] = [];
    for (let i = 0; i < ids.length; i += 200) {
      const { data } = await db.from("device_tokens").select("token").in("user_id", ids.slice(i, i + 200));
      tokens = tokens.concat((data ?? []).map((x: { token: string }) => x.token));
    }
    if (tokens.length === 0) return json({ sent: 0, failed: 0, note: "no devices registered yet" });

    const at = await accessToken();
    let sent = 0;
    let failed = 0;
    const dead: string[] = [];
    for (let i = 0; i < tokens.length; i += 20) {
      await Promise.all(tokens.slice(i, i + 20).map(async (t) => {
        const r = await fetch(`https://fcm.googleapis.com/v1/projects/${SA.project_id}/messages:send`, {
          method: "POST",
          headers: { Authorization: `Bearer ${at}`, "Content-Type": "application/json" },
          body: JSON.stringify({
            message: {
              token: t,
              notification: { title, body: body ?? "" },
              android: { priority: "HIGH" },
            },
          }),
        });
        if (r.ok) {
          sent++;
        } else {
          failed++;
          const e = await r.text();
          if (e.includes("UNREGISTERED") || e.includes("NOT_FOUND")) dead.push(t);
        }
      }));
    }
    if (dead.length > 0) await db.from("device_tokens").delete().in("token", dead);
    return json({ sent, failed });
  } catch (e) {
    return json({ error: String(e) }, 500);
  }
});
