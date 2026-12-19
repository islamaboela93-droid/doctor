#!/usr/bin/env python3
# Patch the live index.html: fix the broken "copy update link" fallback and bump the cx-build marker.
import hashlib, re, sys

SRC = "index.html"
NEW_MARK = "2026-12-19-c71web"

html = open(SRC, encoding="utf-8").read()
orig_len = len(html.encode("utf-8"))

old_clip = 'try{ if(navigator.clipboard)navigator.clipboard.writeText(location.origin+info.url); }catch(e){}'
new_clip = 'var okc=false;try{ if(navigator.clipboard&&navigator.clipboard.writeText){navigator.clipboard.writeText(info.url);okc=true;} }catch(e){}'

old_txt = 'b.textContent="اتنسخ اللينك";'
new_txt = ('b.textContent=okc?"اتنسخ اللينك":"اتفتح اللينك";'
           'var lk=document.createElement("div");'
           'lk.style.cssText="font-size:11px;color:#9FB6BB;word-break:break-all;margin-top:4px;direction:ltr;text-align:left";'
           'lk.textContent=info.url;t.appendChild(lk);')

old_msg = 't.textContent="انسخ اللينك وافتحه في المتصفح عشان تنزّل التحديث";'
new_msg = 't.textContent=okc?"اتنسخ اللينك — افتحه في المتصفح عشان تنزّل التحديث":"افتح اللينك ده في المتصفح عشان تنزّل التحديث";'

for name, s in (("clip", old_clip), ("btn", old_txt), ("msg", old_msg)):
    c = html.count(s)
    if c != 1:
        print("FAIL anchor %s count=%d" % (name, c))
        sys.exit(1)

html = html.replace(old_clip, new_clip, 1)
html = html.replace(old_txt, new_txt, 1)
html = html.replace(old_msg, new_msg, 1)

m = re.search(r'<meta name="cx-build" content="([^"]+)"', html)
if not m:
    print("FAIL meta cx-build not found")
    sys.exit(1)
old_mark = m.group(1)
html = html.replace('<meta name="cx-build" content="%s"' % old_mark,
                    '<meta name="cx-build" content="%s"' % NEW_MARK, 1)

if 'location.origin+info.url' in html:
    print("FAIL broken expr still present")
    sys.exit(1)

open(SRC, "w", encoding="utf-8").write(html)
data = html.encode("utf-8")
print("OLD_MARK=%s" % old_mark)
print("NEW_MARK=%s" % NEW_MARK)
print("BYTES=%d" % len(data))
print("SHA256=%s" % hashlib.sha256(data).hexdigest())
print("OK")
