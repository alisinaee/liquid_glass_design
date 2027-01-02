#!/bin/sh
# Builds the site into build/site: the gallery at its root and the portfolio below it.
# usage: tool/build_site.sh [base-href], from the folder of the example.
set -eu
base=${1:-/liquid_glass_design/}
rm -rf build/site build/portfolio

# The engine comes from the site itself, not from a CDN of Google.
flutter build web --wasm --release --no-web-resources-cdn --base-href "$base" --output build/site
flutter build web --wasm --release --no-web-resources-cdn --base-href "${base}portfolio/" \
  --output build/portfolio \
  -t lib/portfolio.dart

# Neither needs what only the other one shows.
rm -rf build/site/assets/assets/media build/site/assets/assets/content.json
# Of the portfolio's fonts the gallery uses Geist only.
find build/site/assets/assets/fonts -type f ! -name Geist.ttf -delete

# The gallery gives Geist the name Roboto. The portfolio looks as it did without that.
python3 - <<'PY'
import json
p = 'build/portfolio/assets/FontManifest.json'
fonts = [f for f in json.load(open(p)) if f['family'] != 'Roboto']
json.dump(fonts, open(p, 'w'))
PY
rm -rf build/portfolio/assets/assets/gallery

# On a host with cross-origin isolation the portfolio would draw on a second thread, and Skia's
# glyph cache there breaks about every other time the large text of About is drawn. One thread,
# which is also what GitHub Pages gives, does not.
python3 - <<'PY'
p = 'build/portfolio/flutter_bootstrap.js'
s = open(p).read()
at = s.rindex('_flutter.loader.load({')
at += len('_flutter.loader.load({')
open(p, 'w').write(s[:at] + '\n  config: { forceSingleThreadedSkwasm: true },' + s[at:])
PY

# While it loads it says who it is about, as the site does, and does not only spin. Its name and
# roles are set as in the first box of the site, with the rules of its stylesheet and its look.
python3 - <<'PY'
import html, json
who = json.load(open('assets/content.json'))['profile']
name, role, role2 = (html.escape(who[k]) for k in ('name', 'role', 'role2'))
p = 'build/portfolio/index.html'
s = open(p).read()
s = s.replace('<div class="spinner"></div>',
    f'<div class="hero"><div class="in"><h1>{name}</h1><p>{role}<br>{role2}</p></div></div>')
s = s.replace('</style>', """
    @font-face { font-family: 'Site Geist'; src: url('assets/assets/fonts/Geist.ttf'); font-weight: 100 900; }
    @font-face { font-family: 'Site SN Pro'; src: url('assets/assets/fonts/SNPro.ttf'); font-weight: 200 900; }
    #loading .hero {
      --rem: calc(clamp(16px, 9.9px + 0.42vw, 20.8px) * 0.9);
      width: min(100vw - 24px, max(42vw, var(--rem) * 34));
      container-type: inline-size;
      color: #fff;
      text-shadow: 0 0 1px rgb(0 0 0 / 0.5), 0 1px 3px rgb(0 0 0 / 0.42), 0 0 14px rgb(0 0 0 / 0.5);
    }
    #loading .in { padding: clamp(16px, min(36px, 5vw), 64px); }
    #loading h1 {
      margin: 0;
      font: 800 calc(clamp(var(--rem) * 2, 10.2cqi, var(--rem) * 5) * 1.058) / 0.98 'Site Geist', system-ui, sans-serif;
      letter-spacing: -0.03em;
      text-wrap: balance;
    }
    #loading p {
      margin: 0.55em 0 0;
      font: 380 clamp(var(--rem) * 1.0625, 2.9cqi, var(--rem) * 1.5) / 1.28 'Site SN Pro', system-ui, sans-serif;
      letter-spacing: -0.015em;
    }
    @container (min-width: 720px) {
      #loading h1 { font-size: calc(clamp(var(--rem) * 3, 9.4cqi, var(--rem) * 7) * 1.058); }
      #loading p { font-size: clamp(var(--rem) * 1.125, 2.35cqi, var(--rem) * 1.75); }
    }
    @media (max-width: 819.98px) {
      #loading .hero { width: min(100vw - 24px, max(83vw, 280px)); }
    }
    @media (max-width: 480px) {
      #loading .in { padding: 22px; }
    }
  </style>""")
open(p, 'w').write(s)
PY

# The portfolio has a title, a description and colours of its own.
page=build/portfolio/index.html
sed -e '/gallery only: start/,/gallery only: end/d' \
  -e 's|<title>.*</title>|<title>Ali Sinaee in Flutter: liquid_glass_design demo</title>|' \
  -e 's|<meta name="description".*|<meta name="description" content="Ali Sinaee, Senior Flutter Developer and AI-Agent Engineer. Interactive portfolio demo built with liquid_glass_design.">\
  <meta name="robots" content="noindex">\
  <link rel="canonical" href="https://alisinaee.github.io/">|' \
  -e 's/#0a0c1a/#09090a/g' "$page" > "$page.new"
mv "$page.new" "$page"
manifest=build/portfolio/manifest.json
sed -e 's|"name": ".*"|"name": "Ali Sinaee in Flutter"|' \
  -e 's|"short_name": ".*"|"short_name": "Ali Sinaee"|' \
  -e "s|\"description\": \".*\"|\"description\": \"Ali Sinaee's portfolio, rebuilt in Flutter with liquid_glass_design.\"|" \
  -e 's/#0a0c1a/#09090a/g' "$manifest" > "$manifest.new"
mv "$manifest.new" "$manifest"

mv build/portfolio build/site/portfolio
