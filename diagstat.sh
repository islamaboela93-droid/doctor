#!/bin/bash
T=$(gcloud auth print-access-token)
B="https://firestore.googleapis.com/v1/projects/clinic-b1149/databases/(default)/documents/cxrelay/device-f44ab4/diag"
curl -s -H "Authorization: Bearer $T" "$B?pageSize=30" -o /tmp/d.json
echo "DOCS=$(jq '.documents|length' /tmp/d.json)"
jq -r '[.documents[] | {ts:((.fields.ts.integerValue//"0")|tonumber? // 0), j:(.fields.json.stringValue//"")}] | sort_by(.ts) | reverse | .[0].j' /tmp/d.json > /tmp/dg.json
echo "SIZE=$(wc -c < /tmp/dg.json)"
jq -c '{screenW,screenH,outSide,layoutDir,nodeCount,chat,iso,pkg}' /tmp/dg.json
echo "TOTALS:"
jq -c '{n:(.bubbles|length), in:([.bubbles[]|select(.dir=="in")]|length), out:([.bubbles[]|select(.dir=="out")]|length), unknown:([.bubbles[]|select(.dir=="?")]|length), conflict:([.bubbles[]|select(.sig=="conflict")]|length), geoOnly:([.bubbles[]|select(.sig=="geo")]|length), notifOnly:([.bubbles[]|select(.sig=="notif")]|length), both:([.bubbles[]|select(.sig=="both")]|length)}' /tmp/dg.json
echo "BUBBLES (text | l,r,cx,w | side,wide | geo,notif,sig | dir):"
jq -r '.bubbles[] | "\(.t[0:28]) | \(.l),\(.r),\(.cx),\(.w) | \(.side),\(.wide) | \(.geo//"-"),\(.notif//"-"),\(.sig//"-") | \(.dir)"' /tmp/dg.json
echo DONE
