// Worker for the public website (marketmate.cellarworks.dev).
// Everything is served from website/ as before – only /t/<code> (team
// invitations) is rendered here, so the link preview in Messages and the page
// can greet the friend personally: "Lena lädt dich ins Team … ein".

const CODE = /^\/t\/([A-Za-z0-9]{4,10})\/?$/;

const TEXT = {
  de: {
    title: (from, team) =>
      from ? `${from} lädt dich ins Team „${team || 'Market Mate'}“ ein` : `Komm ins Team „${team || 'Market Mate'}“`,
    description: (market) =>
      market
        ? `${market}: gemeinsam unterwegs, alle Stände auf einer Karte. Tippen zum Beitreten.`
        : 'Gemeinsam über den Markt – mit allen Ständen auf einer Karte. Tippen zum Beitreten.',
    codeLabel: 'Team-Code',
    open: 'In Market Mate beitreten',
    get: 'Market Mate laden',
    getNote: 'Noch nicht installiert? Erst laden, dann nochmal auf den Link tippen – oder den Code in der App unter „Team“ eingeben.',
    lang: 'de',
  },
  en: {
    title: (from, team) =>
      from ? `${from} invites you to the team “${team || 'Market Mate'}”` : `Join the team “${team || 'Market Mate'}”`,
    description: (market) =>
      market
        ? `${market}: explore together, every stall on one map. Tap to join.`
        : 'Explore the market together – every stall on one map. Tap to join.',
    codeLabel: 'Team code',
    open: 'Join in Market Mate',
    get: 'Get Market Mate',
    getNote: 'Not installed yet? Get the app, then tap the link again – or enter the code under “Team”.',
    lang: 'en',
  },
};

const esc = (s) =>
  String(s).replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[c]);

/** Query values are shown on the page: trimmed, short, no markup. */
const param = (url, key, max) => (url.searchParams.get(key) || '').replace(/[<>]/g, '').trim().slice(0, max);

export function invitePage(url, acceptLanguage, appStoreUrl) {
  const code = url.pathname.match(CODE)[1].toUpperCase();
  const t = /^en\b/i.test(acceptLanguage || '') ? TEXT.en : TEXT.de;
  const from = param(url, 'from', 30);
  const team = param(url, 'team', 40);
  const market = param(url, 'm', 60);
  const title = t.title(from, team);
  const description = t.description(market);
  const appLink = `marketmate://join?code=${code}`;
  const store = appStoreUrl || 'https://marketmate.cellarworks.dev/';

  return `<!doctype html>
<html lang="${t.lang}">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>${esc(title)}</title>
  <meta name="description" content="${esc(description)}">
  <meta name="robots" content="noindex">
  <meta property="og:type" content="website">
  <meta property="og:site_name" content="Market Mate">
  <meta property="og:url" content="${esc(url.href)}">
  <meta property="og:title" content="${esc(title)}">
  <meta property="og:description" content="${esc(description)}">
  <meta property="og:image" content="https://marketmate.cellarworks.dev/assets/og-image.png">
  <meta property="og:image:width" content="1200">
  <meta property="og:image:height" content="630">
  <meta name="twitter:card" content="summary_large_image">
  <meta name="theme-color" content="#C62828">
  <link rel="icon" href="/assets/favicon.svg" type="image/svg+xml">
  <link rel="apple-touch-icon" href="/assets/apple-touch-icon.png">
  <link rel="stylesheet" href="/style.css">
  <style>
    .invite { min-height: 100vh; display: flex; align-items: center; justify-content: center; padding: 32px 20px; background: var(--sand); }
    .invite-card { max-width: 420px; width: 100%; background: var(--white); border: 1px solid var(--line); border-radius: 14px; overflow: hidden; text-align: center; }
    .invite-awning { height: 18px; background: repeating-linear-gradient(90deg, var(--red) 0 28px, var(--white) 28px 56px); border-bottom: 1px solid var(--line); }
    .invite-body { padding: 28px 24px 32px; }
    .invite-body img.logo { height: 36px; margin-bottom: 20px; }
    .invite-body h1 { font-size: clamp(30px, 8vw, 40px); margin: 0 0 12px; }
    .invite-body p { color: var(--ink-soft); margin: 0 0 24px; }
    .invite-code { font-family: var(--font-display, 'Bebas Neue'), sans-serif; font-size: 56px; letter-spacing: 10px; color: var(--red); line-height: 1; margin: 4px 0 24px; }
    .invite-label { font-size: 12px; letter-spacing: 2px; text-transform: uppercase; color: var(--ink-soft); }
    .invite .btn { display: block; width: 100%; margin-top: 10px; }
    .invite small { display: block; margin-top: 16px; color: var(--ink-soft); }
  </style>
</head>
<body>
  <main class="invite">
    <div class="invite-card">
      <div class="invite-awning"></div>
      <div class="invite-body">
        <img class="logo" src="/assets/logo.svg" alt="Market Mate">
        <h1>${esc(title)}</h1>
        <p>${esc(description)}</p>
        <div class="invite-label">${t.codeLabel}</div>
        <div class="invite-code">${esc(code)}</div>
        <a class="btn btn-primary" href="${esc(appLink)}">${t.open}</a>
        <a class="btn btn-ghost" href="${esc(store)}">${t.get}</a>
        <small>${t.getNote}</small>
      </div>
    </div>
  </main>
</body>
</html>`;
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    if (CODE.test(url.pathname)) {
      return new Response(invitePage(url, request.headers.get('accept-language'), env.APP_STORE_URL), {
        headers: {
          'content-type': 'text/html; charset=utf-8',
          'cache-control': 'public, max-age=300',
          'x-content-type-options': 'nosniff',
        },
      });
    }
    return env.ASSETS.fetch(request);
  },
};
