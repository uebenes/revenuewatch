"""Setzt in Markdown-Absätzen mit mehreren Zeilen harte Umbrüche (Backslash am Zeilenende)."""
import re, sys
for path in sys.argv[1:]:
    lines = open(path, encoding='utf-8').read().split('\n')
    out, in_front = [], False
    for i, line in enumerate(lines):
        if i == 0 and line == '---': in_front = True; out.append(line); continue
        if in_front:
            if line == '---': in_front = False
            out.append(line); continue
        nxt = lines[i + 1] if i + 1 < len(lines) else ''
        plain = lambda l: l.strip() != '' and not re.match(r'^\s*(#|[-*] |\d+\. |\|)', l)
        if plain(line) and plain(nxt) and not line.endswith('\\'):
            line += '\\'
        out.append(line)
    open(path, 'w', encoding='utf-8').write('\n'.join(out))
