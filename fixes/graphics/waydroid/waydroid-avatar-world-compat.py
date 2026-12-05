#!/usr/bin/python3
"""Local Waydroid compatibility choice; affects Android container processes only."""
from pathlib import Path
import re,subprocess,os,tempfile
assert os.geteuid()==0
p=Path('/var/lib/waydroid/lxc/waydroid/config')
if not p.is_file():raise SystemExit(0)
version=subprocess.check_output(['/usr/bin/waydroid','--version'],text=True).strip()
# Fail back to the default restriction for an unvalidated Waydroid version.
# The 1.6.2 compatibility exception sets no_new_privs=0 for the whole container.
value='0' if version=='1.6.2' else '1'
s=p.read_text();pattern=r'(?m)^lxc\.no_new_privs\s*=\s*[01]\s*$'
assert len(re.findall(pattern,s))==1,'LXC configuration changed; review instead of guessing.'
n=re.sub(pattern,'lxc.no_new_privs = '+value,s)
if s!=n:
 fd,name=tempfile.mkstemp(prefix='.avatar-world-',dir=p.parent)
 try:
  with os.fdopen(fd,'w') as f:f.write(n)
  os.chmod(name,0o644);os.replace(name,p)
 finally:
  if os.path.exists(name):os.unlink(name)
print('Waydroid '+version+': lxc.no_new_privs = '+value)
