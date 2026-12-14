from http.server import ThreadingHTTPServer, BaseHTTPRequestHandler
from pathlib import Path

ROOT = Path('/tmp/math-live')
CONTENT_FILE = ROOT / 'content.html'

INDEX = r'''<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Live Math Board</title>
  <script>
    window.MathJax = {
      tex: {
        inlineMath: [['$', '$'], ['\\(', '\\)']],
        displayMath: [['$$', '$$'], ['\\[', '\\]']]
      },
      svg: { fontCache: 'global' }
    };
  </script>
  <script defer src="https://cdn.jsdelivr.net/npm/mathjax@3/es5/tex-svg.js"></script>
  <style>
    :root {
      color-scheme: light;
      --bg: #f7f8fb;
      --panel: #ffffff;
      --ink: #18202a;
      --muted: #667085;
      --line: #e5e7eb;
      --accent: #2563eb;
    }
    * { box-sizing: border-box; }
    body {
      margin: 0;
      background: var(--bg);
      color: var(--ink);
      font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif;
      line-height: 1.55;
    }
    header {
      position: sticky;
      top: 0;
      z-index: 2;
      background: rgba(255,255,255,.94);
      border-bottom: 1px solid var(--line);
      backdrop-filter: blur(8px);
    }
    .bar {
      max-width: 980px;
      margin: 0 auto;
      padding: 14px 22px;
      display: flex;
      align-items: baseline;
      justify-content: space-between;
      gap: 16px;
    }
    h1 { font-size: 20px; margin: 0; }
    .status { color: var(--muted); font-size: 13px; white-space: nowrap; }
    main {
      max-width: 980px;
      margin: 0 auto;
      padding: 24px 22px 80px;
    }
    #content {
      background: var(--panel);
      border: 1px solid var(--line);
      border-radius: 14px;
      padding: 26px 32px;
      box-shadow: 0 8px 24px rgba(15, 23, 42, .06);
      overflow-wrap: anywhere;
    }
    #content h1, #content h2, #content h3 { line-height: 1.25; }
    #content h2 { margin-top: 1.3em; border-bottom: 1px solid var(--line); padding-bottom: .25em; }
    #content table { border-collapse: collapse; width: 100%; margin: 1em 0; }
    #content th, #content td { border: 1px solid var(--line); padding: 7px 9px; vertical-align: top; }
    #content th { background: #f2f4f7; }
    #content blockquote {
      margin: 1em 0;
      padding: 10px 14px;
      border-left: 4px solid var(--accent);
      background: #eff6ff;
    }
    #content code {
      background: #f2f4f7;
      padding: 1px 5px;
      border-radius: 5px;
    }
    .error { color: #b42318; }
    @media (max-width: 700px) {
      #content { padding: 20px 18px; }
      .bar { padding: 12px 16px; }
      main { padding: 16px 12px 60px; }
    }
  </style>
</head>
<body>
  <header><div class="bar"><h1>Live Math Board</h1><div class="status" id="status">connecting…</div></div></header>
  <main><article id="content">Loading…</article></main>
  <script>
    let lastContent = '';
    let mathJaxWasReady = false;

    function getScrollState() {
      const doc = document.documentElement;
      const maxScroll = Math.max(0, doc.scrollHeight - window.innerHeight);
      return {
        ratio: maxScroll > 0 ? window.scrollY / maxScroll : 0,
        atTop: window.scrollY < 5,
        atBottom: maxScroll - window.scrollY < 5
      };
    }

    function restoreScroll(state) {
      const doc = document.documentElement;
      const maxScroll = Math.max(0, doc.scrollHeight - window.innerHeight);
      let target = state.ratio * maxScroll;
      if (state.atTop) target = 0;
      if (state.atBottom) target = maxScroll;
      window.scrollTo(0, target);
    }

    async function refresh() {
      const status = document.getElementById('status');
      const scrollBefore = getScrollState();
      try {
        const response = await fetch('/content', { cache: 'no-store' });
        const text = await response.text();
        const changed = text !== lastContent;
        if (changed) {
          lastContent = text;
          document.getElementById('content').innerHTML = text;
        }
        if (window.MathJax && window.MathJax.typesetPromise && (changed || !mathJaxWasReady)) {
          await window.MathJax.typesetPromise();
          mathJaxWasReady = true;
        }
        if (changed) {
          restoreScroll(scrollBefore);
          requestAnimationFrame(() => restoreScroll(scrollBefore));
          setTimeout(() => restoreScroll(scrollBefore), 120);
        }
        status.textContent = 'live • updated ' + new Date().toLocaleTimeString();
        status.classList.remove('error');
      } catch (error) {
        status.textContent = 'connection problem';
        status.classList.add('error');
      }
    }

    refresh();
    setInterval(refresh, 10000);
  </script>
</body>
</html>
'''

class Handler(BaseHTTPRequestHandler):
    def send_bytes(self, data, content_type='text/html; charset=utf-8'):
        self.send_response(200)
        self.send_header('Content-Type', content_type)
        self.send_header('Cache-Control', 'no-store, no-cache, must-revalidate')
        self.send_header('Content-Length', str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def do_GET(self):
        if self.path == '/':
            self.send_bytes(INDEX.encode('utf-8'))
        elif self.path == '/content':
            if CONTENT_FILE.exists():
                self.send_bytes(CONTENT_FILE.read_bytes())
            else:
                self.send_bytes(b'<p>No content yet.</p>')
        else:
            self.send_error(404)

    def log_message(self, format, *args):
        pass

if __name__ == '__main__':
    server = ThreadingHTTPServer(('127.0.0.1', 8765), Handler)
    print('Live math board: http://127.0.0.1:8765')
    server.serve_forever()
