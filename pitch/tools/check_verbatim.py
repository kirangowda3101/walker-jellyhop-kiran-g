"""Checks every shown line on the repo-artifact cards against its real source (read-only).
Sources: `git show REV:PATH` line N, or the output of `git tag -n1` / `git log --oneline -1 REV`.
Rule: a line without "…" must equal the source line exactly. A line with "…" must be source text cut only at the
"…" marks: the pieces (with the single space next to each "…" removed) appear in the source line in order; if the
line does not start with "…" its first piece is the start of the source line, and if it does not end with "…"
its last piece is the end of the source line."""
import json, os, subprocess, sys

REPO = os.path.expanduser('~/Documents/walker-jellyhop-kiran-g')
SHEET = os.path.expanduser('~/Documents/jellyhop-a8-film-work/film/beat_sheet.json')
E = '…'

def git(*a):
    return subprocess.run(['git', '-C', REPO, *a], check=True, capture_output=True, text=True).stdout

def show(rev, path, n):
    return git('show', f'{rev}:{path}').split('\n')[n - 1], f'git show {rev}:{path} (line {n})'

def tag(name):
    for l in git('tag', '-n1').splitlines():
        if l.split()[0] == name:
            return l, 'git tag -n1'
    raise SystemExit(f'no tag {name}')

def log1(rev):
    return git('log', '--oneline', '-1', rev).rstrip('\n'), f'git log --oneline -1 {rev}'

SOURCES = {
    'B07': [lambda: show('a7', 'TEST-REPORT.md', 7)],
    'B08': [lambda: show('a5', 'CHANGE-BRIEF.md', 1), lambda: show('a6', 'CHANGE-BRIEF.md', 1),
            lambda: show('a7', 'CHANGE-BRIEF.md', 1), lambda: show('a7', 'logs/test_fork_warning_60fps.log', 33)],
    'B09': [lambda: show('fc175e1', 'sessions/a7/launch.sh', 34), lambda: show('fc175e1', 'sessions/a7/launch.sh', 36),
            lambda: show('fc175e1', 'sessions/a7/launch.sh', 44), lambda: show('a7', 'TEST-REPORT.md', 842)],
    'B10': [lambda: show('a7', 'TEST-REPORT.md', 560), lambda: show('a7', 'TEST-REPORT.md', 564),
            lambda: show('a7', 'TEST-REPORT.md', 599), lambda: show('f34dd20', 'pitch/PROJECT-BRIEF.md', 19)],
    'B14': [lambda: show('dc70834', 'pitch/FRICTIONAL.md', 1), lambda: show('dc70834', 'pitch/FRICTIONAL.md', 12),
            lambda: show('f34dd20', 'pitch/PROJECT-BRIEF.md', 29)],
    'B15': [lambda: tag('a5'), lambda: tag('a6'), lambda: tag('a7'), lambda: log1('fe9a1f0'), lambda: log1('5c0fb9a'),
            lambda: show('a7', 'TEST-REPORT.md', 700)],
}

def check(shown, src):
    if E not in shown:
        return shown == src
    pieces = shown.split(E)
    pieces = [p[:-1] if i < len(pieces) - 1 and p.endswith(' ') else p for i, p in enumerate(pieces)]
    pieces = [p[1:] if i > 0 and p.startswith(' ') else p for i, p in enumerate(pieces)]
    if pieces[0] and not src.startswith(pieces[0]):
        return False
    if pieces[-1] and not src.endswith(pieces[-1]):
        return False
    pos = 0
    for p in pieces:
        if not p:
            continue
        i = src.find(p, pos)
        if i < 0:
            return False
        pos = i + len(p)
    return True

sheet = json.load(open(SHEET))
beats = {b['beat_id']: b for b in sheet['beats']}
bad = 0
for bid, srcs in SOURCES.items():
    lines = beats[bid]['shot']['remotion']['props']['artifactLines']
    if len(lines) != len(srcs):
        print(f'{bid}: {len(lines)} lines shown but {len(srcs)} sources mapped'); bad += 1; continue
    for i, (shown, get) in enumerate(zip(lines, srcs), 1):
        src, how = get()
        ok = check(shown, src)
        bad += not ok
        print(f'{bid} line {i}: {"PASS" if ok else "FAIL"}  [{how}]  {"cut with …" if E in shown else "exact"}')
        if not ok:
            print('   shown :', repr(shown)); print('   source:', repr(src[:300]))
print('FAILURES:', bad)
sys.exit(1 if bad else 0)
