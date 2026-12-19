#!/bin/bash
set -e
cd ~
rm -rf pub75 && mkdir -p pub75 && cd pub75
BASE=https://clinic-b1149.web.app
for f in index.html booking.html cx-ai-config.js cx-ai.js cx-avail.js cx-book.js cx-config.js cx-licence.js cx-sync.js sw.js manifest.webmanifest favicon-32.png icon-192.png icon-512.png apple-touch-icon.png; do
  curl -sf -o "$f" "$BASE/$f" || echo "MISS $f"
done
echo "LIVE_INDEX_BYTES=$(wc -c < index.html)"
cp ~/patch4.py .
python3 patch4.py || exit 1
cat > firebase.json <<'JSON'
{"hosting":{"public":".","ignore":["firebase.json",".firebaserc","**/.*","patch4.py"]}}
JSON
cat > .firebaserc <<'JSON'
{"projects":{"default":"clinic-b1149"}}
JSON
gcloud config set account islamaboela93@gmail.com >/dev/null 2>&1 || true
firebase deploy --only hosting --project clinic-b1149 --non-interactive
echo "== VERIFY =="
sleep 6
curl -s "$BASE/index.html?cb=$RANDOM" -o /tmp/v5.html
echo "BYTES=$(wc -c < /tmp/v5.html)"
grep -o 'cx-build" content="[^"]*"' /tmp/v5.html | head -1
echo "UNK=$(grep -c 'الاتجاه مش متأكد' /tmp/v5.html)"
echo DONE
