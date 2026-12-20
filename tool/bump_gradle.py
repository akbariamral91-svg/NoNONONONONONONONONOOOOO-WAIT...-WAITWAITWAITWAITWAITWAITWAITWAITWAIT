#!/usr/bin/env python3
"""نسخه‌های Gradle/AGP/Kotlin را پیش از ساخت تنظیم می‌کند (setup_android.py آن را اجرا می‌کند)."""
import os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
AND = os.path.join(ROOT, 'android')
AGP, KOTLIN, GRADLE = '8.7.3', '2.1.0', '8.10.2'

def ver(v):
    return tuple(int(x) for x in re.findall(r'\d+', v)[:3])

def bump(path, pattern, new, flags=0):
    if not os.path.exists(path):
        return False
    s = open(path, encoding='utf-8').read()
    def rep(m):
        return m.group(0) if ver(m.group(2)) >= ver(new) else m.group(1) + new + m.group(3)
    t, n = re.subn(pattern, rep, s, flags=flags)
    if n and t != s:
        open(path, 'w', encoding='utf-8').write(t)
        print('✓', os.path.relpath(path, ROOT), '->', new)
    return bool(n)

found = {}

for name in ('settings.gradle', 'settings.gradle.kts'):
    p = os.path.join(AND, name)
    found['AGP'] = found.get('AGP') or bump(p, r'(id\s*\(?\s*["\']com\.android\.application["\']\s*\)?\s*version\s*\(?\s*["\'])([\d.]+)(["\'])', AGP)
    found['Kotlin'] = found.get('Kotlin') or bump(p, r'(id\s*\(?\s*["\']org\.jetbrains\.kotlin\.android["\']\s*\)?\s*version\s*\(?\s*["\'])([\d.]+)(["\'])', KOTLIN)

found['Gradle'] = bump(os.path.join(AND, 'gradle/wrapper/gradle-wrapper.properties'),
     r'(distributionUrl=.*gradle-)([\d.]+)(-(?:all|bin)\.zip)', GRADLE)
missing = [k for k in ('AGP', 'Kotlin', 'Gradle') if not found.get(k)]
if missing:
    sys.exit('نسخه پیدا نشد: ' + ', '.join(missing))
print('bump_gradle: تمام')
