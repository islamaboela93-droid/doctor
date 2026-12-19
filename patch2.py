#!/usr/bin/env python3
# Fix ordering: the visible link line must be appended AFTER the message text is set.
import hashlib, re, sys

SRC = "index.html"
NEW_MARK = "2026-12-19-c71web2"

html = open(SRC, encoding="utf-8").read()

old = ('b.textContent=okc?"اتنسخ اللينك":"اتفتح اللينك";'
       'var lk=document.createElement("div");'
       'lk.style.cssText="font-size:11px;color:#9FB6BB;word-break:break-all;margin-top:4px;direction:ltr;text-align:left";'
       'lk.textContent=info.url;t.appendChild(lk);')
new = 'b.textContent=okc?"اتنسخ اللينك":"اتفتح اللينك";'

old2 = 't.textContent=okc?"اتنسخ اللينك — افتحه في المتصفح عشان تنزّل التحديث":"افتح اللينك ده في المتصفح عشان تنزّل التحديث";'
new2 = (old2 +
        'var lk=document.createElement("div");'
        'lk.style.cssText="font-size:11px;color:#9FB6BB;word-break:break-all;margin-top:4px;direction:ltr;text-align:left";'
        'lk.textContent=info.url;t.appendChild(lk);')

for name, s in (("btn", old), ("msg", old2)):
    c = html.count(s)
    if c != 1:
        print("FAIL anchor %s count=%d" % (name, c))
        sys.exit(1)

html = html.replace(old, new, 1)
html = html.replace(old2, new2, 1)

m = re.search(r'<meta name="cx-build" content="([^"]+)"', html)
if not m:
    print("FAIL meta")
    sys.exit(1)
old_mark = m.group(1)
html = html.replace('<meta name="cx-build" content="%s"' % old_mark,
                    '<meta name="cx-build" content="%s"' % NEW_MARK, 1)

if 'location.origin+info.url' in html:
    print("FAIL broken expr present")
    sys.exit(1)

open(SRC, "w", encoding="utf-8").write(html)
data = html.encode("utf-8")
print("OLD_MARK=%s" % old_mark)
print("NEW_MARK=%s" % NEW_MARK)
print("BYTES=%d" % len(data))
print("SHA256=%s" % hashlib.sha256(data).hexdigest())
print("OK")
