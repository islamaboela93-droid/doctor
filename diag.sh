#!/bin/bash
T=$(gcloud auth print-access-token)
B="https://firestore.googleapis.com/v1/projects/clinic-b1149/databases/(default)/documents"
echo "== LIVE =="
curl -s https://clinic-b1149.web.app/index.html -o /tmp/v.html
echo "BYTES=$(wc -c < /tmp/v.html)"
grep -o 'cx-build" content="[^"]*"' /tmp/v.html | head -1
echo "OLD_EXPR=$(grep -c 'location.origin+info.url' /tmp/v.html) NEW_EXPR=$(grep -c 'writeText(info.url)' /tmp/v.html)"
echo "== DEVICE =="
curl -s -H "Authorization: Bearer $T" "$B/cxrelay/device-f44ab4" > /tmp/dev.json
jq -c '.fields | with_entries(.value = (.value.stringValue // .value.integerValue // .value.booleanValue // .value.arrayValue // .value))' /tmp/dev.json
echo "== MSGS BEFORE =="
curl -s -H "Authorization: Bearer $T" "$B/cxrelay/device-f44ab4/messages?pageSize=300" > /tmp/m.json
echo "TOTAL=$(jq '.documents|length' /tmp/m.json)"
echo "SCREEN=$(jq '[.documents[]|select(.fields.src.stringValue=="screen")]|length' /tmp/m.json)"
echo "== SAMPLE NEWEST 12 =="
jq -r '[.documents[]|{ts:(.fields.ts.stringValue//.fields.iso.stringValue//""),dir:(.fields.dir.stringValue//""),src:(.fields.src.stringValue//""),app:(.fields.app.stringValue//""),conv:(.fields.conv.stringValue//""),text:((.fields.text.stringValue//"")|.[0:35])}]|sort_by(.ts)|reverse|.[0:12][]|[.ts,.dir,.src,.app,.conv,.text]|@tsv' /tmp/m.json
echo "== DELETE SCREEN =="
jq -r '.documents[]|select(.fields.src.stringValue=="screen")|.name' /tmp/m.json > /tmp/del.txt
echo "TO_DELETE=$(grep -c . /tmp/del.txt)"
while read -r n; do [ -n "$n" ] && curl -s -X DELETE -H "Authorization: Bearer $T" "https://firestore.googleapis.com/v1/$n" -o /dev/null; done < /tmp/del.txt
curl -s -H "Authorization: Bearer $T" "$B/cxrelay/device-f44ab4/messages?pageSize=300" > /tmp/a.json
echo "AFTER=$(jq '.documents|length' /tmp/a.json)"
echo "AFTER_SCREEN=$(jq '[.documents[]|select(.fields.src.stringValue=="screen")]|length' /tmp/a.json)"
echo "== DIAG DOCS =="
curl -s -H "Authorization: Bearer $T" "$B/cxrelay/device-f44ab4/diag?pageSize=5" > /tmp/diag.json
jq -c '.documents[]? | {id:(.name|split("/")|last), f:(.fields|with_entries(.value=(.value.stringValue // .value.integerValue // .value.booleanValue // .value)))}' /tmp/diag.json 2>/dev/null | head -c 1200
echo
echo DONE
