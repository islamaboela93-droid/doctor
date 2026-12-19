#!/bin/bash
T=$(gcloud auth print-access-token)
B="https://firestore.googleapis.com/v1/projects/clinic-b1149/databases/(default)/documents/cxrelay/device-f44ab4/diag"
curl -s -H "Authorization: Bearer $T" "$B?pageSize=20" -o /tmp/d.json
echo "COUNT=$(jq '.documents|length' /tmp/d.json)"
echo "DOCS:"
jq -r '.documents[] | [(.name|split("/")|last), (.fields.iso.stringValue//"-"), (.fields.chat.stringValue//"-"), ((.fields.json.stringValue//"")|length|tostring)] | @tsv' /tmp/d.json
jq -r '[.documents[] | {n:(.name|split("/")|last), ts:((.fields.ts.integerValue//"0")|tonumber? // 0), j:(.fields.json.stringValue//"")}] | sort_by(.ts) | reverse | .[0].j' /tmp/d.json > /tmp/dg.json
echo "SIZE=$(wc -c < /tmp/dg.json)"
jq -c '{screenW,screenH,outSide,layoutDir,nodeCount,chat,iso,pkg}' /tmp/dg.json
echo "BUBBLES:"
jq -r '.bubbles[0:10][] | [(.t//""), (.l|tostring), (.r|tostring), (.cx|tostring), (.side//""), (.status|tostring), (.dir//"")] | @tsv' /tmp/dg.json
echo "NODES_SAMPLE:"
jq -r '.nodes[0:8][] | [(.d|tostring), (.c//""), (.v//""), (.b//""), (.t//"")] | @tsv' /tmp/dg.json
echo DONE
