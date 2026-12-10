#!/usr/bin/env python3
"""Write a labelled excerpt of a `claude -p --output-format stream-json` transcript.

Usage (from the repository root; Python standard library only):
    python3 -I scripts/excerpt_session.py sessions/a9/<name>.jsonl [more.jsonl ...]

For each transcript it writes sessions/a9/<name>.excerpt.md next to it, containing:
  - a label block: path, size, line count and SHA-256 (from `shasum -a 256`, cross-checked with hashlib);
  - the prompt file it ran (prompts/<assignment>/<name>.md, matched by name; its SHA-256);
  - in this order: every tool call (tool name, description, and the command or file path, each truncated to
    300 characters), every tool error (first 300 characters), every permission denial verbatim, the result
    event's fields (without `result`), and the full final report (the result event's `result`).
It then scans the excerpt for anything that looks like a credential (`sk-`, `api_key`, `token=`,
`Authorization`), redacts credential-shaped values, and lists every hit and redaction at the end of the file
and on stdout. It stops with an error on anything unexpected (a missing file, an unparsable line, no result
event, an excerpt of 1 MB or more).
"""
import hashlib
import json
import pathlib
import re
import subprocess
import sys

LIMIT = 300
MAX_BYTES = 1_000_000

# Markers to scan for, and the credential-shaped values that get redacted.
SCAN = ["sk-", "api_key", "token=", "Authorization"]
REDACT = [
    (re.compile(r"sk-[A-Za-z0-9_\-]{16,}"), "sk-[REDACTED]"),
    (re.compile(r"(api_key[\"']?\s*[:=]\s*[\"']?)[^\s\"',}]+", re.I), r"\1[REDACTED]"),
    (re.compile(r"(token=)[^\s&\"',}]+", re.I), r"\1[REDACTED]"),
    (re.compile(r"(Authorization[\"']?\s*[:=]\s*[\"']?(?:Bearer\s+|Basic\s+)?)[^\s\"',}]+", re.I), r"\1[REDACTED]"),
]


def die(msg: str) -> None:
    sys.exit(f"excerpt_session.py: ERROR: {msg}")


def cut(value, n: int = LIMIT) -> str:
    s = "" if value is None else str(value)
    s = s.replace("\r", "")
    return s if len(s) <= n else s[:n] + f" […truncated, {len(s)} chars]"


def fence(text: str) -> str:
    """A fenced block that can't be closed early by backticks inside the text."""
    longest = max((len(m) for m in re.findall(r"`+", text)), default=0)
    ticks = "`" * max(3, longest + 1)
    return f"{ticks}\n{text}\n{ticks}"


def shasum(path: pathlib.Path) -> str:
    out = subprocess.run(["shasum", "-a", "256", str(path)], capture_output=True, text=True)
    if out.returncode != 0:
        die(f"shasum failed for {path}: {out.stderr.strip()}")
    digest = out.stdout.split()[0]
    if digest != hashlib.sha256(path.read_bytes()).hexdigest():
        die(f"shasum and hashlib disagree for {path}")
    return digest


def tool_target(name: str, inp: dict) -> str:
    """The command or file path of a tool call (or the most telling input field)."""
    for key in ("command", "file_path", "notebook_path", "path", "pattern", "url", "query", "prompt", "skill"):
        if key in inp and inp[key] not in (None, ""):
            extra = ""
            if key == "pattern" and inp.get("path"):
                extra = f"  (path {inp['path']})"
            return f"{key}: {inp[key]}{extra}"
    return "input: " + json.dumps(inp, ensure_ascii=False)


def text_of(content) -> str:
    if isinstance(content, str):
        return content
    if isinstance(content, list):
        parts = []
        for c in content:
            if isinstance(c, dict):
                parts.append(str(c.get("text", c.get("content", ""))))
            else:
                parts.append(str(c))
        return "\n".join(parts)
    return str(content)


def excerpt(path: pathlib.Path) -> pathlib.Path:
    if not path.is_file():
        die(f"no such transcript: {path}")
    raw = path.read_bytes()
    lines = raw.decode("utf-8").splitlines()
    size = len(raw)
    digest = shasum(path)

    # The prompt file: prompts/<assignment>/<same name>.md
    prompt = pathlib.Path("prompts") / path.parent.name / (path.stem + ".md")
    if not prompt.is_file():
        die(f"prompt file not found for {path}: {prompt}")

    calls, errors, denials, result, uses = [], [], [], None, {}
    for no, line in enumerate(lines, 1):
        try:
            d = json.loads(line)
        except json.JSONDecodeError as e:
            die(f"{path}:{no}: not JSON ({e})")
        t = d.get("type")
        if t == "system" and d.get("subtype") == "permission_denied":
            denials.append((no, line))
        if t == "result":
            result = (no, d)
        msg = d.get("message") if isinstance(d.get("message"), dict) else {}
        content = msg.get("content")
        if not isinstance(content, list):
            continue
        for c in content:
            if not isinstance(c, dict):
                continue
            if t == "assistant" and c.get("type") == "tool_use":
                inp = c.get("input") or {}
                calls.append((no, c.get("id"), c.get("name"), inp.get("description", ""), tool_target(c.get("name"), inp)))
                uses[c.get("id")] = len(calls)
            if t == "user" and c.get("type") == "tool_result" and c.get("is_error"):
                errors.append((no, c.get("tool_use_id"), text_of(c.get("content"))))
    if result is None:
        die(f"{path}: no result event")
    rno, rev = result

    out = []
    mb = size / 1_000_000
    out.append(f"# EXCERPT of {path.as_posix()}\n")
    out.append(f"> **EXCERPT of {path.as_posix()}** — the full transcript is {mb:.2f} MB ({size:,} bytes), "
               f"{len(lines)} lines, SHA-256 `{digest}` (from `shasum -a 256`); it is kept locally and not committed "
               f"because it exceeds ~1 MB.\n>\n"
               f"> Generated by `scripts/excerpt_session.py` (session 05). Long fields are truncated to {LIMIT} characters "
               f"and marked `[…truncated, N chars]`. Transcript line numbers are given as `L<n>`.\n")
    out.append("## Prompt\n")
    out.append(f"- Prompt file: `{prompt.as_posix()}` ({prompt.stat().st_size:,} bytes, SHA-256 `{shasum(prompt)}`).")
    out.append("- Matched by name. The transcript itself doesn't contain the prompt text: its first user event is a tool result.\n")

    out.append(f"## 1. Tool calls ({len(calls)})\n")
    for i, (no, tid, name, desc, target) in enumerate(calls, 1):
        out.append(f"{i}. L{no} **{name}**: {cut(desc) or '(no description)'}")
        out.append("")
        out.append(fence(cut(target)))
        out.append("")

    out.append(f"## 2. Tool errors ({len(errors)})\n")
    if not errors:
        out.append("None: no tool result in this transcript has `is_error: true`.\n")
    for no, tid, text in errors:
        ref = f"call {uses[tid]}" if tid in uses else f"tool_use_id {tid}"
        out.append(f"- L{no} ({ref}):\n")
        out.append(fence(cut(text)))
        out.append("")

    out.append(f"## 3. Permission denials\n")
    out.append(f"From the result event (L{rno}), `permission_denials`, verbatim:\n")
    out.append(fence(json.dumps(rev.get("permission_denials"), indent=2, ensure_ascii=False)))
    out.append("")
    out.append(f"`permission_denied` system events in the stream: {len(denials)}" + (", verbatim:" if denials else "."))
    out.append("")
    for no, line in denials:
        out.append(f"- L{no}:\n")
        out.append(fence(line))
        out.append("")

    out.append(f"## 4. Result event fields (L{rno}; `result` is in section 5)\n")
    fields = {k: v for k, v in rev.items() if k != "result"}
    out.append(fence(json.dumps(fields, indent=2, ensure_ascii=False)))
    out.append("")

    out.append("## 5. Final report (the result event's `result`, in full)\n")
    out.append(str(rev.get("result", "")))
    out.append("")

    body = "\n".join(out)

    # Credential scan and redaction.
    hits = []
    for ln, text in enumerate(body.splitlines(), 1):
        for marker in SCAN:
            start = 0
            while (k := text.find(marker, start)) >= 0:
                hits.append((ln, marker, text[max(0, k - 30):k + 40]))
                start = k + 1
    redactions = []
    new_lines = []
    for ln, text in enumerate(body.splitlines(), 1):
        for rx, repl in REDACT:
            text, n = rx.subn(repl, text)
            if n:
                redactions.append((ln, rx.pattern, n))
        new_lines.append(text)
    body = "\n".join(new_lines)

    scan = ["## Credential scan\n",
            f"Markers searched in this excerpt: {', '.join('`' + m + '`' for m in SCAN)}. Hits: {len(hits)}. "
            f"Credential-shaped values redacted: {sum(n for _, _, n in redactions)}."]
    if hits:
        scan.append("\nHits (excerpt line, marker, context; the context is shown after redaction):\n")
        for ln, marker, ctx in hits:
            shown = ctx
            for rx, repl in REDACT:
                shown = rx.sub(repl, shown)
            scan.append(f"- line {ln}: `{marker}` in {json.dumps(shown, ensure_ascii=False)}")
    if redactions:
        scan.append("\nRedactions (excerpt line, pattern, count):\n")
        for ln, pat, n in redactions:
            scan.append(f"- line {ln}: `{pat}` × {n}")
    body = body + "\n" + "\n".join(scan) + "\n"

    dest = path.with_name(path.stem + ".excerpt.md")
    dest.write_text(body, encoding="utf-8")
    n = dest.stat().st_size
    if n >= MAX_BYTES:
        die(f"{dest} is {n} bytes, not under 1 MB")
    print(f"{dest}: {n:,} bytes; source {size:,} bytes, {len(lines)} lines, sha256 {digest}; "
          f"{len(calls)} tool calls, {len(errors)} tool errors, {len(denials)} denial events, "
          f"{len(rev.get('permission_denials') or [])} in result; scan hits {len(hits)}, "
          f"redactions {sum(n for _, _, n in redactions)}")
    for ln, marker, ctx in hits:
        print(f"  hit line {ln}: {marker}")
    for ln, pat, k in redactions:
        print(f"  REDACTED line {ln}: {pat} x{k}")
    return dest


def main() -> None:
    if len(sys.argv) < 2:
        die("usage: python3 -I scripts/excerpt_session.py <transcript.jsonl> [...]")
    for arg in sys.argv[1:]:
        excerpt(pathlib.Path(arg))


if __name__ == "__main__":
    main()
