const CORS = {
	"Access-Control-Allow-Origin": "*",
	"Access-Control-Allow-Methods": "GET,POST,OPTIONS",
	"Access-Control-Allow-Headers": "Content-Type",
	"Content-Type": "application/json; charset=utf-8",
};

export default {
	async fetch(req, env) {
		if (req.method === "OPTIONS") return new Response(null, { headers: CORS });
		const id = env.ROOM.idFromName("global");
		return env.ROOM.get(id).fetch(req);
	},
};

const MAX_HISTORY = 100;
const MAX_TEXT = 300;
const SEND_GAP_MS = 1500;
const ONLINE_TTL_MS = 45000;
const POLL_HOLD_MS = 20000;
const OWNER_ID = 8605387982;
const CLEAR_MS = 600000;
const ANN_KEEP_MS = 3600000;
// Кто может писать анонсы. Добавляй сюда ID администраторов.
const ADMIN_IDS = new Set([String(OWNER_ID)]);

function cleanStr(v, max) {
	return String(v == null ? "" : v).replace(/[\u0000-\u001f\u007f]/g, " ").trim().slice(0, max);
}

export class ChatRoom {
	constructor(state, env) {
		this.state = state;
		this.env = env;
		this.msgs = [];
		this.seq = 0;
		this.waiters = new Set();
		this.presence = new Map();
		this.lastSend = new Map();
		this.loaded = false;
	}

	purge() {
		const now = Date.now();
		const before = this.msgs.length;
		this.msgs = this.msgs.filter((m) => {
			const keep = m.owner ? ANN_KEEP_MS : CLEAR_MS;
			return now - m.ts < keep;
		});
		if (this.msgs.length !== before) this.persist();
	}

	async load() {
		if (this.loaded) return;
		try {
			const data = await this.state.storage.get("room");
			if (data) {
				this.msgs = Array.isArray(data.msgs) ? data.msgs : [];
				this.seq = Number(data.seq) || 0;
			}
		} catch (e) {}
		this.loaded = true;
	}

	async persist() {
		try {
			await this.state.storage.put("room", { msgs: this.msgs.slice(-MAX_HISTORY), seq: this.seq });
		} catch (e) {}
	}

	json(obj, status = 200) {
		return new Response(JSON.stringify(obj), { status, headers: CORS });
	}

	online() {
		const now = Date.now();
		for (const [k, v] of this.presence) if (now - v.ts > ONLINE_TTL_MS) this.presence.delete(k);
		return [...this.presence.values()].map((v) => ({ uid: v.uid, user: v.user, nick: v.nick || "", place: v.place, avatar: v.avatar || "" }));
	}

	wake() {
		for (const w of this.waiters) w();
		this.waiters.clear();
	}

	async fetch(req) {
		await this.load();
		this.purge();
		const url = new URL(req.url);

		if (url.pathname === "/send" && req.method === "POST") {
			let b;
			try { b = await req.json(); } catch (e) { return this.json({ ok: false, error: "bad json" }, 400); }
			const uid = cleanStr(b.uid, 24);
			const user = cleanStr(b.user, 32);
			const real = cleanStr(b.real, 32);
			const nick = cleanStr(b.nick, 32);
			const avatar = cleanStr(b.avatar, 24);
			const place = cleanStr(b.place, 60);
			const text = cleanStr(b.text, MAX_TEXT);
			if (!uid || !user || !text) return this.json({ ok: false, error: "empty" }, 400);

			const now = Date.now();
			const last = this.lastSend.get(uid) || 0;
			if (now - last < SEND_GAP_MS) return this.json({ ok: false, error: "rate" }, 429);
			this.lastSend.set(uid, now);
			this.presence.set(uid, { uid, user, nick, place, avatar, ts: now });

			this.seq += 1;
			const m = { id: this.seq, uid, user, nick, real, avatar, place, text, ts: now };
			this.msgs.push(m);
			if (this.msgs.length > MAX_HISTORY) this.msgs.shift();
			await this.persist();
			this.wake();
			return this.json({ ok: true, id: m.id });
		}

		if (url.pathname === "/announce" && req.method === "POST") {
			let b;
			try { b = await req.json(); } catch (e) { return this.json({ ok: false, error: "bad json" }, 400); }
			const uid = cleanStr(b.uid, 24);
			const text = cleanStr(b.text, 200);
			if (!ADMIN_IDS.has(uid) || !text) return this.json({ ok: false, error: "denied" }, 403);
			const now = Date.now();
			this.seq += 1;
			const nick = cleanStr(b.nick, 32);
			const role = uid === String(OWNER_ID) ? "OWNER" : "ADMIN";
			const m = { id: this.seq, uid, user: role, nick, real: "raster22828", avatar: "", place: "", text, ts: now, owner: true, role };
			this.msgs.push(m);
			if (this.msgs.length > MAX_HISTORY) this.msgs.shift();
			await this.persist();
			this.wake();
			return this.json({ ok: true, id: m.id });
		}

		if (url.pathname === "/poll") {
			const after = parseInt(url.searchParams.get("after") || "0", 10) || 0;
			const uid = cleanStr(url.searchParams.get("uid"), 24);
			const user = cleanStr(url.searchParams.get("user"), 32);
			const place = cleanStr(url.searchParams.get("place"), 60);
			if (uid && user) this.presence.set(uid, { uid, user, place, ts: Date.now() });

			const snapshot = () => this.json({
				ok: true,
				seq: this.seq,
				messages: this.msgs.filter((m) => m.id > after),
				online: this.online(),
			});

			if (after < this.seq) return snapshot();

			await new Promise((resolve) => {
				let done = false;
				const finish = () => {
					if (done) return;
					done = true;
					this.waiters.delete(finish);
					clearTimeout(timer);
					resolve();
				};
				const timer = setTimeout(finish, POLL_HOLD_MS);
				this.waiters.add(finish);
			});
			return snapshot();
		}

		if (url.pathname === "/" || url.pathname === "/status") {
			return this.json({ ok: true, service: "HISANNO Live Chat", online: this.online().length, seq: this.seq });
		}

		return this.json({ ok: false, error: "not found" }, 404);
	}
}
