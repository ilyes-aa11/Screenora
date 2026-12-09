// Minimal in-memory, fixed-window rate limiter (per IP), so the server needs
// no extra dependency. It resets on restart and is per process: fine for one
// instance; use a shared store (e.g. Redis) if you run several.
function rateLimit({ windowMs, max, message = 'Too many attempts, try again later' }) {
    const hits = new Map(); // ip -> { count, resetAt }

    // Drop expired entries so the map can't grow forever.
    setInterval(() => {
        const now = Date.now();
        for (const [ip, entry] of hits) {
            if (entry.resetAt <= now) hits.delete(ip);
        }
    }, windowMs).unref();

    return function rateLimitMiddleware(req, res, next) {
        const now = Date.now();
        const ip = req.ip;
        let entry = hits.get(ip);
        if (!entry || entry.resetAt <= now) {
            entry = { count: 0, resetAt: now + windowMs };
            hits.set(ip, entry);
        }
        entry.count++;
        if (entry.count > max) {
            res.set('Retry-After', String(Math.ceil((entry.resetAt - now) / 1000)));
            return res.status(429).json({ message });
        }
        next();
    };
}

module.exports = { rateLimit };
