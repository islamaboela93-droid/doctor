#!/bin/bash
# Fetch the live site files, patch index.html, deploy to Firebase Hosting.
set -e
cd ~
rm -rf pub71 && mkdir -p pub71 && cd pub71
BASE=https://clinic-b1149.web.app
for f in index.html booking.html cx-ai-config.js cx-ai.js cx-avail.js cx-book.js cx-config.js cx-licence.js cx-sync.js sw.js manifest.webmanifest favicon-32.png icon-192.png icon-512.png apple-touch-icon.png; do
  curl -sf -o "$f" "$BASE/$f" || echo "MISS $f"
done
echo "LIVE_INDEX_BYTES=$(wc -c < index.html)"
cp ~/patch_upd.py .
python3 patch_upd.py || exit 1
cat > firebase.json <<'JSON'
{"hosting":{"public":".","ignore":["firebase.json",".firebaserc","**/.*","patch_upd.py"]}}
JSON
cat > .firebaserc <<'JSON'
{"projects":{"default":"clinic-b1149"}}
JSON
gcloud config set account islamaboela93@gmail.com >/dev/null 2>&1 || true
firebase deploy --only hosting --project clinic-b1149 --non-interactive
