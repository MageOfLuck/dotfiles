"""Stream Linux metrics while the performance drawer is loaded."""
import json
import shutil
import time
from pathlib import Path


def read(path):
    try:
        return path.read_text().strip()
    except OSError:
        return ""


def number(path):
    try:
        return int(read(path))
    except ValueError:
        return None


def temperature(folder, labels):
    sensors = {read(p): p for p in folder.glob("temp*_label")}
    for label in labels:
        if label in sensors:
            p = sensors[label]
            value = number(p.with_name(p.name.replace("label", "input")))
            if value is not None:
                return round(value / 1000, 1)
    return None


def ticks():
    fields = list(map(int, read(Path("/proc/stat")).splitlines()[0].split()[1:9]))
    return sum(fields), sum(fields[3:5])


def snapshot(previous, current):
    elapsed = current[0] - previous[0]
    idle = current[1] - previous[1]
    data = {"cpu": round(100 * (1 - idle / elapsed)) if elapsed else None}
    for hw in Path("/sys/class/hwmon").glob("hwmon*"):
        if read(hw / "name") in ("k10temp", "zenpower", "coretemp"):
            data["cpuTemp"] = temperature(hw, ("Tctl", "Tdie", "Package id 0"))
            break
    cards = [p.parent for p in Path("/sys/class/drm").glob("card[0-9]*/device/gpu_busy_percent")]
    if cards:
        gpu = max(cards, key=lambda p: number(p / "mem_info_vram_total") or 0)
        data["gpu"] = number(gpu / "gpu_busy_percent")
        for hw in (gpu / "hwmon").glob("hwmon*"):
            data["gpuTemp"] = temperature(hw, ("edge",))
            break
    mem = dict(line.split()[:2] for line in read(Path("/proc/meminfo")).splitlines())
    if "MemTotal:" in mem and "MemAvailable:" in mem:
        total = int(mem["MemTotal:"])
        data["ram"] = [(total - int(mem["MemAvailable:"])) * 1024, total * 1024]
    disk = shutil.disk_usage("/")
    data["storage"] = [disk.used, disk.total]
    return data


if __name__ == "__main__":
    previous = ticks()
    time.sleep(0.2)
    while True:
        current = ticks()
        print(json.dumps(snapshot(previous, current)), flush=True)
        previous = current
        time.sleep(1)
