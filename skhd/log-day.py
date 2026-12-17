#!/usr/bin/env python3
"""Prepare a daily Markdown file and print the location to open in Zed."""

import argparse
import calendar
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


def cursor_line(lines, stamp):
    section = "Log" if stamp else "To-do"
    start = section_start(lines, section)
    end = section_end(lines, start)
    if stamp:
        insert = end
        while insert > start + 1 and not lines[insert - 1].strip():
            insert -= 1
        lines[insert:end] = ["", f"### {stamp}", "", ""]
        return insert + 3
    if end > start + 1 and not lines[end - 1].strip():
        return end
    lines.insert(end, "")
    return end + 1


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


def prepare_day(directory, day, stamp, *, open_log=False):
    path = directory / f"{day.isoformat()}.md"
    try:
        original = path.read_bytes()
    except FileNotFoundError:
        original = None

    newline = "\r\n" if original and b"\r\n" in original else "\n"
    encoding = "utf-8-sig" if original and original.startswith(BOM_UTF8) else "utf-8"
    original_lines = original.decode(encoding).splitlines() if original else []
    if open_log and original is not None:
        return f"{path}:{latest_log_line(original_lines)}:1"

    lines = original_lines.copy()
    if not any(line.strip() for line in lines):
        number = day.day
        suffix = "th" if 11 <= number <= 13 else {1: "st", 2: "nd", 3: "rd"}.get(number % 10, "th")
        lines = [f"# {number}{suffix} {day:%B %Y}", ""]

    ensure_sections(lines)
    line = latest_log_line(lines) if open_log else cursor_line(lines, stamp)
    if lines != original_lines:
        write_note(path, (newline.join(lines) + newline).encode(encoding), original)
    return f"{path}:{line}:1"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", type=Path)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--open-day", metavar="DATE")
    mode.add_argument("--open-log", action="store_true")
    args = parser.parse_args()

    now = datetime.now()
    today = now.date()
    try:
        day = today if args.open_day is None else resolve_day(args.open_day, today)
        stamp = now.strftime("%H:%M") if args.open_day is None and not args.open_log else None
        print(prepare_day(args.directory.absolute(), day, stamp, open_log=args.open_log))
    except (OSError, ValueError, OverflowError) as error:
        parser.exit(1, f"{error}\n")


if __name__ == "__main__":
    main()
