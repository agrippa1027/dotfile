#!/usr/bin/env python3
"""Read daily Markdown notes, build the agenda and safely save edited drafts."""

import argparse
import calendar
import hashlib
import json
import sys
from codecs import BOM_UTF8
from datetime import date, datetime, timedelta
import os
from pathlib import Path
import re
import stat
from tempfile import NamedTemporaryFile


DATE_PROMPT = "Enter YYYY-MM-DD, today, tomorrow, or a weekday."
HEADING = re.compile(r"^ {0,3}(#{1,2})[ \t]+(.*)$")
FENCE = re.compile(r"^ {0,3}(`{3,}|~{3,})(.*)$")


def resolve_day(query, today):
    query = query.strip().casefold()
    if query == "today":
        return today
    if query == "tomorrow":
        return today + timedelta(days=1)
    for weekday, name in enumerate(calendar.day_name):
        if query in (name.casefold(), calendar.day_abbr[weekday].casefold()):
            return today + timedelta(days=(weekday - today.weekday()) % 7)
    if re.fullmatch(r"\d{4}-\d{2}-\d{2}", query):
        return date.fromisoformat(query)
    raise ValueError(DATE_PROMPT)


def headings(lines):
    fence = ""
    for index, line in enumerate(lines):
        marker = FENCE.match(line)
        if fence:
            if marker and marker[1].startswith(fence) and not marker[2].strip():
                fence = ""
            continue
        if marker:
            fence = marker[1]
            fence_start = index
            continue
        heading = HEADING.match(line)
        if heading:
            yield index, heading[1], heading[2].strip()
    if fence:
        # Treat the start of a fence that runs to EOF as a section boundary.
        yield fence_start, "", ""


def section_end(lines, start):
    return next((index for index, _, _ in headings(lines) if index > start), len(lines))


def section_start(lines, section):
    return next((index for index, level, name in headings(lines) if level == "##" and name == section), None)


def ensure_sections(lines):
    sections = {}
    for index, level, name in headings(lines):
        if level == "##":
            sections.setdefault(name, index)
    missing = [name for name in ("Plan", "To-do") if name not in sections]
    if missing:
        if missing == ["To-do"]:
            insert = section_end(lines, sections["Plan"])
        else:
            insert = 1 if lines[0].startswith("# ") else 0
            while insert < len(lines) and not lines[insert].strip():
                insert += 1
        block = [""] if insert and lines[insert - 1].strip() else []
        for name in missing:
            block.extend([f"## {name}", ""])
        lines[insert:insert] = block
    if "Log" not in sections:
        insert = next((index for index, level, _ in headings(lines) if not level), len(lines))
        padding = [""] if insert and lines[insert - 1].strip() else []
        lines[insert:insert] = [*padding, "## Log", ""]


def insert_timestamp(lines, stamp):
    start = section_start(lines, "Log")
    end = section_end(lines, start)
    insert = end
    while insert > start + 1 and not lines[insert - 1].strip():
        insert -= 1
    lines[insert:end] = ["", f"### {stamp}", "", ""]
    return insert + 4


def latest_log_line(lines):
    start = section_start(lines, "Log")
    end = len(lines) if start is None else section_end(lines, start)
    return next((index + 1 for index in range(end - 1, -1, -1) if lines[index].strip()), 1)


def write_note(path, content, original):
    target = path.resolve()
    target.parent.mkdir(parents=True, exist_ok=True)
    output = NamedTemporaryFile(dir=target.parent, prefix=f".{target.name}.", delete=False)
    temporary = Path(output.name)
    try:
        with output:
            if original is not None:
                os.fchmod(output.fileno(), stat.S_IMODE(target.stat().st_mode))
            output.write(content)
        if (target.read_bytes() if target.exists() else None) != original:
            raise OSError(f"{path} changed while it was being opened. Try the shortcut again.")
        temporary.replace(target)
    finally:
        temporary.unlink(missing_ok=True)


def draft(directory, day, mode, stamp=None):
    path = directory / f"{day.isoformat()}.md"
    try:
        original = path.read_bytes()
    except FileNotFoundError:
        original = None

    encoding = "utf-8-sig" if original and original.startswith(BOM_UTF8) else "utf-8"
    original_lines = original.decode(encoding).splitlines() if original else []
    lines = original_lines.copy()
    if not any(line.strip() for line in lines):
        number = day.day
        suffix = "th" if 11 <= number <= 13 else {1: "st", 2: "nd", 3: "rd"}.get(number % 10, "th")
        lines = [f"# {number}{suffix} {day:%B %Y}", ""]

    if mode == "latest" and original_lines:
        line = latest_log_line(lines)
    else:
        ensure_sections(lines)
        if mode in ("todo", "plan"):
            heading = "To-do" if mode == "todo" else "Plan"
            start = section_start(lines, heading)
            pos = section_end(lines, start)
            while pos > start + 1 and not lines[pos - 1].strip():
                pos -= 1
            lines.insert(pos, "- [ ] " if mode == "todo" else "- ")
            line = pos + 1
        else:
            line = insert_timestamp(lines, stamp) if stamp else latest_log_line(lines)
    return {"lines": lines, "line": line, "revision": revision(original), "day": day.isoformat()}


def revision(data):
    return hashlib.sha256(data).hexdigest() if data is not None else "new"


def save(directory, day, data):
    path = directory / f"{day.isoformat()}.md"
    raw = path.read_bytes() if path.exists() else None
    if revision(raw) != data["revision"]:
        raise ValueError("File changed on disk. Draft kept open. Use :SaveCopy to keep a separate copy.")
    newline = "\r\n" if raw and b"\r\n" in raw else "\n"
    encoding = "utf-8-sig" if raw and raw.startswith(BOM_UTF8) else "utf-8"
    content = (newline.join(data["lines"]) + newline).encode(encoding)
    if content != raw:
        write_note(path, content, raw)
    return revision(content)


def agenda(directory):
    # Each task stays in its source file. Ignore fenced examples and empty items.
    days = {}
    for path in sorted(directory.glob("????-??-??.md")):
        try:
            day = date.fromisoformat(path.stem)
        except ValueError:
            continue
        raw = path.read_bytes()
        lines = raw.decode("utf-8-sig").splitlines()
        section = ""
        fence = ""
        items = []
        for number, line in enumerate(lines, 1):
            marker = FENCE.match(line)
            if fence:
                if marker and marker[1].startswith(fence) and not marker[2].strip():
                    fence = ""
                continue
            if marker:
                fence = marker[1]
                continue
            heading = HEADING.match(line)
            if heading:
                section = heading[2].strip()
                continue
            box = re.match(r"^\s*[-+*]\s+\[([ xX])\]\s+(.+)", line)
            if box and box[2].strip():
                items.append({"kind": "task" if box[1] == " " else "done",
                              "text": box[2].strip(), "line": number})
            elif section == "Plan" and line.strip() and not box:
                items.append({"kind": "plan", "text": re.sub(r"^[-*+] +", "", line.strip()), "line": number})
        days[day.isoformat()] = {"items": items, "revision": revision(raw)}
    return days


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", type=Path)
    parser.add_argument("mode", choices=("capture","latest","todo","plan","read","agenda","save","toggle","resolve","copy"))
    parser.add_argument("day", nargs="?", default="today")
    args = parser.parse_args()
    directory = args.directory.absolute()
    now = datetime.now()
    try:
        day = resolve_day(args.day, now.date())
        if args.mode == "resolve":
            result = day.isoformat()
        elif args.mode == "agenda":
            result = agenda(directory)
        elif args.mode == "copy":
            data = json.load(sys.stdin)
            directory.mkdir(parents=True, exist_ok=True)
            with NamedTemporaryFile(dir=directory, prefix=f"{day}-draft-", suffix=".md", delete=False) as f:
                f.write(("\n".join(data["lines"]) + "\n").encode())
                result = f.name
        elif args.mode in ("save", "toggle"):
            data = json.load(sys.stdin)
            if args.mode == "toggle":
                path = directory / f"{day.isoformat()}.md"
                raw = path.read_bytes()
                if revision(raw) != data["revision"]:
                    raise ValueError("Day changed on disk. Refresh the agenda with r.")
                lines = raw.decode("utf-8-sig").splitlines()
                i = data["line"] - 1
                box = re.match(r"^(\s*[-+*]\s+\[)([ xX])(\].*)$", lines[i])
                if not box:
                    raise ValueError("Task changed. Refresh with r.")
                lines[i] = box[1] + ("x" if box[2] == " " else " ") + box[3]
                data["lines"] = lines
            result = save(directory, day, data)
        elif args.mode == "read":
            raw = (directory / f"{day.isoformat()}.md").read_bytes()
            result = {"lines": raw.decode("utf-8-sig").splitlines(), "line": 1,
                      "revision": revision(raw), "day": day.isoformat()}
        else:
            stamp = now.strftime("%H:%M") if args.mode == "capture" else None
            result = draft(directory, day, args.mode, stamp)
        print(json.dumps(result))
    except (OSError, ValueError, OverflowError, IndexError) as error:
        parser.exit(1, f"{error}\n")


if __name__ == "__main__":
    main()
