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

# While it loads it says who it is about, as the site does, and does not only spin.
python3 - <<'PY'
p = 'build/portfolio/index.html'
s = open(p).read()
s = s.replace('<div class="spinner"></div>', '<p style="font:600 20px/1.5 system-ui,sans-serif;text-align:center;margin:24px">Ali Sinaee<br>'
    '<span style="font-weight:400;font-size:16px">Senior Flutter Developer and AI-Agent Engineer<br>Loading…</span></p>')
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
