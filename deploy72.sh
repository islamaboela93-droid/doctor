#!/bin/bash
set -e
cd ~
rm -rf pub72 && mkdir -p pub72 && cd pub72
BASE=https://clinic-b1149.web.app
for f in index.html booking.html cx-ai-config.js cx-ai.js cx-avail.js cx-book.js cx-config.js cx-licence.js cx-sync.js sw.js manifest.webmanifest favicon-32.png icon-192.png icon-512.png apple-touch-icon.png; do
  curl -sf -o "$f" "$BASE/$f" || echo "MISS $f"
done
echo "LIVE_INDEX_BYTES=$(wc -c < index.html)"
cp ~/patch2.py .
python3 patch2.py || exit 1
cat > firebase.json <<'JSON'
{"hosting":{"public":".","ignore":["firebase.json",".firebaserc","**/.*","patch2.py"]}}
JSON
cat > .firebaserc <<'JSON'
{"projects":{"default":"clinic-b1149"}}
JSON
gcloud config set account islamaboela93@gmail.com >/dev/null 2>&1 || true
firebase deploy --only hosting --project clinic-b1149 --non-interactive
echo "== VERIFY =="
curl -s "$BASE/index.html" -o /tmp/v2.html
echo "BYTES=$(wc -c < /tmp/v2.html)"
grep -o 'cx-build" content="[^"]*"' /tmp/v2.html | head -1
echo "DONE"
