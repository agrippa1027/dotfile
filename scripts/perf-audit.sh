#!/usr/bin/env bash
set -euo pipefail

echo "== Interactive Zsh startup =="
[[ ${TERM:-dumb} != dumb ]] || export TERM=xterm-256color
python3 -c '
import resource
import statistics
import subprocess
import time

def startup():
    start = time.perf_counter()
    subprocess.run(["zsh", "-ic", "exit"], check=True)
    return (time.perf_counter() - start) * 1000

startup()  # Warm the completion cache before measuring.
before = resource.getrusage(resource.RUSAGE_CHILDREN)
samples = [startup() for _ in range(9)]
after = resource.getrusage(resource.RUSAGE_CHILDREN)
cpu = after.ru_utime + after.ru_stime - before.ru_utime - before.ru_stime
print(f"Median {statistics.median(samples):.1f} ms, mean CPU {1000 * cpu / len(samples):.1f} ms, "
      f"peak child RSS {after.ru_maxrss / 1024**2:.1f} MiB ({len(samples)} runs)")
'

echo
echo "== Top memory consumers =="
ps -amxo pid,%mem,%cpu,comm | sed -n '1,16p'

echo
echo "== Launch agents count =="
launchctl list | awk 'END { print "loaded agents/services:", NR - 1 }'

echo
echo "== Config disk usage =="
du -sh "$HOME/.config"

echo
echo "== Battery + thermal snapshot =="
pmset -g batt
pmset -g therm
