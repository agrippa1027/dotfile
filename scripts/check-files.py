"""Check the configuration files and cross-application shortcuts from ~/.config."""

import json
import re
import tomllib
from pathlib import Path


def unique_keys(pairs):
    settings = {}
    for key, value in pairs:
        if key in settings:
            raise ValueError(f"Duplicate key {key!r}")
        settings[key] = value
    return settings


def load_settings(path):
    text = path.read_text()
    if path.suffix == ".toml":
        return tomllib.loads(text)
    if path.suffix == ".jsonc" or path.parent.name == "zed":
        # Preserve quoted strings (including URLs) when stripping JSONC syntax.
        string = r'("(?:[^"\\]|\\.)*")'
        text = re.sub(string + r'|//[^\n]*|/\*.*?\*/', r'\1', text, flags=re.S)
        text = re.sub(string + r'|,(?=\s*[}\]])', r'\1', text)
    return json.loads(text, object_pairs_hook=unique_keys)


def check_shortcuts():
    keys = load_settings(Path("aerospace/aerospace.toml"))["mode"]["main"]["binding"]
    for key in "1234567890a":
        assert keys[f"alt-{key}"] == f"workspace {key}", f"Wrong workspace for {key}"
    for key in "1234567890":
        assert keys[f"alt-shift-{key}"].endswith(f"follow {key}")
        assert keys[f"ctrl-alt-shift-{key}"].endswith(f"send {key}")

    bindings = {}
    for line in Path("skhd/skhdrc").read_text().splitlines():
        if not line.strip() or line.lstrip().startswith("#"):
            continue
        key, _, command = line.partition(":")
        key = " ".join(key.split())
        assert key not in bindings, f"Duplicate shortcut: {key}"
        assert command.strip(), f"Empty shortcut: {key}"
        bindings[key] = command.strip()
    assert bindings["cmd - return"].endswith("/usr/bin/open -na Ghostty")
    assert bindings["cmd + shift - return"] == "/usr/bin/open -a Firefox"
    for key in "c v a q w space tab f s o k backspace".split():
        assert f"cmd - {key}" not in bindings, f"Global shortcut overrides Cmd-{key}"

    ghostty = Path("ghostty/config").read_text().splitlines()
    assert "macos-titlebar-style = hidden" in ghostty
    for number, key in enumerate(("shift", "alt", "alt+shift"), start=2):
        assert rf"keybind = {key}+enter=text:\x1b[13;{number}u" in ghostty, key


def check_settings():
    patterns = (
        "starship.toml", "yazi/yazi.toml", "yazi/theme.toml", "yazi/package.toml",
        "yazi/flavors/*/flavor.toml", "zed/settings.json", "zed/keymap.json",
        "fastfetch/*.jsonc", "nvim/*.json", "opencode/opencode.jsonc",
        "opencode/cli.json", "opencode/tui.json", "opencode/themes/*.json",
    )
    for pattern in patterns:
        files = list(Path().glob(pattern))
        assert files, f"Missing settings: {pattern}"
        for path in files:
            try:
                load_settings(path)
            except ValueError as error:
                raise SystemExit(f"{path}: {error}") from error


if __name__ == "__main__":
    check_settings()
    check_shortcuts()
