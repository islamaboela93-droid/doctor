#!/usr/bin/env python3
# Make the in-app update check periodic (every 5 min) and on returning to the foreground.
import hashlib, re, sys

SRC = "index.html"
NEW_MARK = "2026-12-19-c73web"

html = open(SRC, encoding="utf-8").read()

old = '''  fetch("https://raw.githubusercontent.com/islamaboela93-droid/doctor/main/native-version.json?t="+Date.now(),{cache:"no-store"}).then(function(r){return r.json()}).then(function(j){
   if(!j||!j.versionCode||!j.url)return;
   if(shown()===String(j.versionCode))return;
   var inst=vc();
   if(inst>0&&j.versionCode<=inst)return;
   bar(j);
  }).catch(function(){});'''

new = '''  function cxUpdCheck(){
   fetch("https://raw.githubusercontent.com/islamaboela93-droid/doctor/main/native-version.json?t="+Date.now(),{cache:"no-store"}).then(function(r){return r.json()}).then(function(j){
    if(!j||!j.versionCode||!j.url)return;
    if(shown()===String(j.versionCode))return;
    var inst=vc();
    if(inst>0&&j.versionCode<=inst)return;
    bar(j);
   }).catch(function(){});
  }
  cxUpdCheck();
  setInterval(cxUpdCheck,5*60*1000);
  document.addEventListener("visibilitychange",function(){if(document.visibilityState==="visible")cxUpdCheck()});'''

c = html.count(old)
if c != 1:
    print("FAIL anchor count=%d" % c)
    sys.exit(1)
html = html.replace(old, new, 1)

m = re.search(r'<meta name="cx-build" content="([^"]+)"', html)
if not m:
    print("FAIL meta")
    sys.exit(1)
old_mark = m.group(1)
html = html.replace('<meta name="cx-build" content="%s"' % old_mark,
                    '<meta name="cx-build" content="%s"' % NEW_MARK, 1)

if 'setInterval(cxUpdCheck' not in html:
    print("FAIL interval missing")
    sys.exit(1)

open(SRC, "w", encoding="utf-8").write(html)
data = html.encode("utf-8")
print("OLD_MARK=%s" % old_mark)
print("NEW_MARK=%s" % NEW_MARK)
print("BYTES=%d" % len(data))
print("SHA256=%s" % hashlib.sha256(data).hexdigest())
print("OK")
