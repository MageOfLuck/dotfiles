#!/usr/bin/env python3
"""Read a single dashboard snapshot from Linux procfs."""
import json
import os


def snapshot():
    with open("/proc/uptime", encoding="ascii") as uptime:
        seconds = int(float(uptime.read().split()[0]))

    memory = {}
    with open("/proc/meminfo", encoding="ascii") as meminfo:
        for line in meminfo:
            if line.startswith(("MemTotal:", "MemAvailable:")):
                key, value, *_ = line.split()
                memory[key] = int(value)
                if len(memory) == 2:
                    break
    total = memory["MemTotal:"]
    used = total - memory["MemAvailable:"]
    return {
        "host": os.uname().nodename,
        "uptime": f"{seconds // 86400}d {(seconds // 3600) % 24}h {(seconds // 60) % 60}m",
        "memory": f"{used / 1048576:.1f} / {total / 1048576:.1f} GiB ({used / total:.0%})",
    }


if __name__ == "__main__":
    print(json.dumps(snapshot()))
