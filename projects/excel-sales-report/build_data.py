"""Build the Data sheet of the Excel sales report from a synthetic orders dataset.

Run: python build_data.py
Creates sales_data.csv and sales_report.xlsx (Data sheet only). The Summary sheet,
formulas and charts are added afterwards with Excel-compatible tooling.
"""
import csv
import random
from datetime import date, timedelta

from openpyxl import Workbook
from openpyxl.styles import Font, PatternFill, Alignment

random.seed(7)

REGIONS = {"North": 1.0, "South": 0.8, "East": 1.2, "West": 0.9}
CATEGORIES = {
    "Laptops": [("Pro 14 Laptop", 1200), ("Air 13 Laptop", 900), ("Gaming 16 Laptop", 1600)],
    "Accessories": [("Wireless Mouse", 25), ("Mechanical Keyboard", 80), ("USB-C Hub", 45)],
    "Monitors": [("24in Monitor", 180), ("27in 4K Monitor", 420)],
    "Software": [("Office Suite", 130), ("Security Suite", 60)],
}
SEGMENTS = ["Consumer", "Small Business", "Enterprise"]
CAT_W = {"Laptops": 3, "Accessories": 6, "Monitors": 3, "Software": 2}

rows = []
start = date(2025, 1, 1)
for i in range(1, 1201):
    d = start + timedelta(days=random.randint(0, 364))
    region = random.choices(list(REGIONS), [REGIONS[r] for r in REGIONS])[0]
    cat = random.choices(list(CAT_W), list(CAT_W.values()))[0]
    product, price = random.choice(CATEGORIES[cat])
    seg = random.choices(SEGMENTS, [5, 3, 2])[0]
    qty = random.randint(1, 3) if cat in ("Laptops", "Monitors") else random.randint(1, 8)
    if seg == "Enterprise":
        qty *= random.randint(2, 5)
    if d.month in (11, 12) and random.random() < 0.35:  # holiday uplift
        qty += random.randint(1, 3)
    discount = random.choice([0, 0, 0, 0.05, 0.10, 0.15]) if seg != "Enterprise" else random.choice([0.10, 0.15, 0.20])
    rows.append([f"ORD{2000 + i}", d, region, cat, product, seg, qty, price, discount])

rows.sort(key=lambda r: r[1])
header = ["Order ID", "Order Date", "Region", "Category", "Product", "Segment", "Quantity", "Unit Price", "Discount", "Revenue"]

with open("sales_data.csv", "w", newline="", encoding="utf-8") as f:
    w = csv.writer(f)
    w.writerow(header[:-1])
    for r in rows:
        w.writerow([r[0], r[1].isoformat()] + r[2:])

wb = Workbook()
ws = wb.active
ws.title = "Data"
ws.append(header)
for idx, r in enumerate(rows, start=2):
    ws.append(r + [f"=G{idx}*H{idx}*(1-I{idx})"])
for c in ws[1]:
    c.font = Font(bold=True, color="FFFFFF")
    c.fill = PatternFill("solid", fgColor="1F4E79")
    c.alignment = Alignment(horizontal="center")
for idx in range(2, len(rows) + 2):
    ws[f"B{idx}"].number_format = "yyyy-mm-dd"
    ws[f"H{idx}"].number_format = "$#,##0.00"
    ws[f"I{idx}"].number_format = "0%"
    ws[f"J{idx}"].number_format = "$#,##0.00"
for col, w_ in zip("ABCDEFGHIJ", [12, 12, 10, 14, 22, 16, 10, 12, 10, 14]):
    ws.column_dimensions[col].width = w_
ws.freeze_panes = "A2"
ws.auto_filter.ref = f"A1:J{len(rows) + 1}"
wb.save("sales_report.xlsx")
print(f"{len(rows)} orders written")
