"""即時連線模擬器:在還沒裝感測器之前,模擬三色燈 / 氣壓 / 電流 / 溫濕度送進監測系統。

  python tools/telemetry_sim.py               # 送到 http://127.0.0.1:8000
  python tools/telemetry_sim.py http://192.168.1.25:8000

實際上線時,改由感測器閘道器用同樣格式 POST 到 /api/telemetry:
  {"machine_id": "ET1", "light": "green|yellow|red|off", "air_pressure": 6.1, "current_a": 3.2,
   "temperature": 24.5, "humidity": 55}
"""
import json
import random
import sys
import time
import urllib.request

BASE = (sys.argv[1] if len(sys.argv) > 1 else "http://127.0.0.1:8000").rstrip("/")
MACHINES = ["D83", "D85", "D88", "F1", "F2"] + [f"VRS-{i}" for i in range(1, 7)] + [f"ET{i}" for i in range(1, 7)]
state = {m: "green" for m in MACHINES}
for m in ("ET2", "ET3", "ET4"):
    state[m] = "off"
state["ET1"] = "red"
state["D85"] = "yellow"


def send(items):
    req = urllib.request.Request(BASE + "/api/telemetry", data=json.dumps(items).encode(),
                                 headers={"Content-Type": "application/json"})
    urllib.request.urlopen(req, timeout=5).read()


rnd = random.Random()
print(f"模擬即時數據送往 {BASE}(Ctrl+C 停止)")
while True:
    items = []
    for m in MACHINES:
        if state[m] in ("green", "yellow") and rnd.random() < 0.03:
            state[m] = rnd.choice(["yellow", "green", "red"])
        elif state[m] == "red" and m != "ET1" and rnd.random() < 0.1:
            state[m] = "green"
        it = {"machine_id": m, "light": state[m]}
        if m.startswith("ET") or m.startswith("D") or m.startswith("F"):
            it["air_pressure"] = round(6.2 + rnd.gauss(0, 0.05) - (0.7 if m == "ET1" else 0), 2)
        it["current_a"] = round((0.4 if state[m] == "off" else 3.5) + rnd.gauss(0, 0.2), 1)
        it["humidity"] = round(55 + rnd.gauss(0, 1))
        items.append(it)
    send(items)
    time.sleep(3)
