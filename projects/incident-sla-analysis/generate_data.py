"""Generate a synthetic ITSM incident dataset (no real company data).

Run: python generate_data.py
Creates incidents.csv (about 3,000 rows covering Jan-Dec 2025).
"""
import csv
import random
from datetime import datetime, timedelta

random.seed(42)

APPS = {
    # app: (category, is_gxp, weight)
    "LIMS": ("Lab Systems", 1, 10),
    "SDMS": ("Lab Systems", 1, 8),
    "Power BI Reports": ("Analytics", 0, 12),
    "Data Gateway": ("Analytics", 0, 6),
    "ERP Finance": ("Business", 0, 9),
    "Document Management": ("Quality", 1, 8),
    "Training Portal": ("Quality", 1, 5),
    "Batch Records": ("Manufacturing", 1, 7),
    "CRM": ("Business", 0, 6),
    "HR Portal": ("Business", 0, 4),
}
CAUSES = ["Access / Permissions", "Data Refresh Failure", "Connectivity", "Application Bug",
          "Infrastructure", "User Error", "Configuration", "Vendor Issue"]
PRIORITY = {"P1": (4, 0.05), "P2": (8, 0.15), "P3": (24, 0.45), "P4": (72, 0.35)}  # SLA hours, share
GROUPS = ["L2 Support", "L2 Support", "L2 Support", "L3 Support", "Infrastructure", "Vendor"]

apps = list(APPS)
weights = [APPS[a][2] for a in apps]
prios = list(PRIORITY)
pweights = [PRIORITY[p][1] for p in prios]

start = datetime(2025, 1, 1)
rows = []
for i in range(1, 3001):
    app = random.choices(apps, weights)[0]
    cat, gxp, _ = APPS[app]
    prio = random.choices(prios, pweights)[0]
    sla_h = PRIORITY[prio][0]
    opened = start + timedelta(days=random.random() * 364, hours=random.random() * 23)
    # Weekday/business-hours bias: month-end spike for analytics apps
    if app in ("Power BI Reports", "Data Gateway") and random.random() < 0.3:
        opened = opened.replace(day=min(28, random.choice([1, 2, 3, 28])))
    cause = random.choice(CAUSES)
    if app == "Data Gateway" and random.random() < 0.6:
        cause = "Connectivity"
    if app == "Power BI Reports" and random.random() < 0.5:
        cause = "Data Refresh Failure"
    grp = random.choice(GROUPS)
    # resolution time: lognormal around ~60% of SLA; vendor/L3/infra take longer
    mult = {"L2 Support": 0.5, "L3 Support": 0.9, "Infrastructure": 1.0, "Vendor": 1.3}[grp]
    if gxp:
        mult *= 1.1  # extra validation/documentation effort
    hours = max(0.25, random.lognormvariate(0, 0.6) * sla_h * mult * 0.7)
    resolved = opened + timedelta(hours=hours)
    reopened = 1 if random.random() < (0.12 if cause == "Application Bug" else 0.05) else 0
    rows.append([
        f"INC{100000 + i}", app, cat, gxp, prio, cause, grp,
        opened.strftime("%Y-%m-%d %H:%M"), resolved.strftime("%Y-%m-%d %H:%M"),
        round(hours, 2), sla_h, reopened,
    ])

with open("incidents.csv", "w", newline="", encoding="utf-8") as f:
    w = csv.writer(f)
    w.writerow(["incident_id", "application", "app_category", "is_gxp", "priority", "root_cause",
                "assignment_group", "opened_at", "resolved_at", "resolution_hours", "sla_hours", "reopened"])
    w.writerows(rows)
print(f"Wrote {len(rows)} rows to incidents.csv")
