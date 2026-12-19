#!/usr/bin/env python3
# Never claim a direction we are not sure of: unknown ("?") messages render neutral, not as incoming.
import hashlib, re, sys

SRC = "index.html"
NEW_MARK = "2026-12-19-c75web"

html = open(SRC, encoding="utf-8").read()

pairs = []

pairs.append((
    'dir:(m.dir==="out"?"out":"in")',
    'dir:(m.dir==="out"?"out":(m.dir==="in"?"in":"?"))'
))

pairs.append((
    ',(m.dir==="out"?"أنت: ":"")+(m.app==="business"?"بزنس · ":"")+(m.text||"")',
    ',(m.dir==="out"?"أنت: ":(m.dir==="in"?"":"؟ "))+(m.app==="business"?"بزنس · ":"")+(m.text||"")'
))

old_b = '''   var out=(m.dir==="out");
   items.push(h("div",{key:m.id,style:{display:"flex",justifyContent:out?"flex-end":"flex-start",marginBottom:6}},
    h("div",{style:{maxWidth:"82%",background:out?"#DCF3E3":"#fff",border:"1px solid "+(out?"#BFE3CB":"#E4ECEB"),borderRadius:out?"12px 12px 4px 12px":"12px 12px 12px 4px",padding:"8px 10px",boxShadow:"0 2px 8px -6px rgba(16,48,58,.3)"}},
     h("div",{style:{fontSize:12,color:out?"#1B7A43":"#0F8B8D",fontWeight:800,marginBottom:2}},out?"اتبعتت من التطبيق · "+m.device:(m.device+(m.app==="business"?" · بزنس":""))),
     h("div",{style:{fontSize:14,color:"#10303A",whiteSpace:"pre-wrap",wordBreak:"break-word"}},m.text),
     h("div",{style:{fontSize:10,color:"#7C979D",textAlign:out?"right":"left",marginTop:3}},CxRelayFmt(m.ts)))));'''

new_b = '''   var out=(m.dir==="out"), unk=(m.dir!=="out"&&m.dir!=="in");
   items.push(h("div",{key:m.id,style:{display:"flex",justifyContent:out?"flex-end":(unk?"center":"flex-start"),marginBottom:6}},
    h("div",{style:{maxWidth:"82%",background:out?"#DCF3E3":(unk?"#F2F5F5":"#fff"),border:"1px solid "+(out?"#BFE3CB":(unk?"#DCE4E4":"#E4ECEB")),borderRadius:out?"12px 12px 4px 12px":(unk?"12px":"12px 12px 12px 4px"),padding:"8px 10px",boxShadow:"0 2px 8px -6px rgba(16,48,58,.3)"}},
     h("div",{style:{fontSize:12,color:out?"#1B7A43":(unk?"#6B7F84":"#0F8B8D"),fontWeight:800,marginBottom:2}},out?"اتبعتت من التطبيق · "+m.device:(unk?"الاتجاه مش متأكد · "+m.device:(m.device+(m.app==="business"?" · بزنس":"")))),
     h("div",{style:{fontSize:14,color:"#10303A",whiteSpace:"pre-wrap",wordBreak:"break-word"}},m.text),
     h("div",{style:{fontSize:10,color:"#7C979D",textAlign:out?"right":(unk?"center":"left"),marginTop:3}},CxRelayFmt(m.ts)))));'''

pairs.append((old_b, new_b))

for i, (old, new) in enumerate(pairs):
    c = html.count(old)
    if c != 1:
        print("FAIL anchor %d count=%d" % (i, c))
        sys.exit(1)

for old, new in pairs:
    html = html.replace(old, new, 1)

m = re.search(r'<meta name="cx-build" content="([^"]+)"', html)
if not m:
    print("FAIL meta")
    sys.exit(1)
old_mark = m.group(1)
html = html.replace('<meta name="cx-build" content="%s"' % old_mark,
                    '<meta name="cx-build" content="%s"' % NEW_MARK, 1)

open(SRC, "w", encoding="utf-8").write(html)
data = html.encode("utf-8")
print("OLD_MARK=%s" % old_mark)
print("NEW_MARK=%s" % NEW_MARK)
print("BYTES=%d" % len(data))
print("SHA256=%s" % hashlib.sha256(data).hexdigest())
print("OK")
