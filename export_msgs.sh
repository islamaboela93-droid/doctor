#!/bin/bash
# Safety export: copy every relay message to a JSON file before anything is changed or deleted.
# Nothing here deletes or modifies. Prints the export path, count, sha256 and the direction breakdown.
T=$(gcloud auth print-access-token)
B="https://firestore.googleapis.com/v1/projects/clinic-b1149/databases/(default)/documents"
curl -s -H "Authorization: Bearer $T" "$B/cxrelay/device-f44ab4/messages?pageSize=300" -o /tmp/msgs_raw.json
OUT="/tmp/cxrelay-messages-$(date +%Y%m%d-%H%M%S).json"
jq '[.documents[] | {id:(.name|split("/")|last), ts:((.fields.ts.integerValue//"0")|tonumber? // 0), iso:(.fields.iso.stringValue//""), app:(.fields.app.stringValue//""), conv:(.fields.conv.stringValue//""), sender:(.fields.sender.stringValue//""), text:(.fields.text.stringValue//""), dir:(.fields.dir.stringValue//""), dsig:(.fields.dsig.stringValue//""), src:(.fields.src.stringValue//"")}] | sort_by(.ts)' /tmp/msgs_raw.json > "$OUT"
echo "EXPORTED=$(jq 'length' "$OUT")"
echo "FILE=$OUT"
echo "SHA256=$(sha256sum "$OUT" | cut -d' ' -f1)"
echo "BY_DIR:"
jq -c 'group_by(.dir) | map({dir:.[0].dir, n:length})' "$OUT"
echo "BY_SRC:"
jq -c 'group_by(.src) | map({src:.[0].src, n:length})' "$OUT"
echo "NEWEST_5:"
jq -r '.[-5:][] | "\(.iso) | \(.src) | \(.dir)/\(.dsig) | \(.sender) | \(.text[0:30])"' "$OUT"
echo DONE
