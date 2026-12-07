"""Read-only workbook analyzer and authenticated FamilyRecipes API uploader.

This tool never connects to SQL Server and never emits SQL. The optional JSON
manifest contains source cells for review. Persistent writes are performed only
by the authenticated API, which derives HouseholdId from TenantContext.

Install: python -m pip install -r database/requirements.txt
Analyze: python database/import_menu_workbook.py path/to/workbook.xlsx
Upload:  set FAMILYRECIPES_API_URL and FAMILYRECIPES_ACCESS_TOKEN, then add --upload
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import sys
import urllib.error
import urllib.request
import uuid
from datetime import date, datetime, time
from pathlib import Path
from typing import Any

from openpyxl import load_workbook

REQUIRED_SHEETS = {"на месяц", "салаты", "список покупок", "спсиок по неделям"}
MAX_FILE_SIZE = 15_000_000


def json_value(value: Any) -> Any:
    if isinstance(value, (datetime, date, time)):
        return value.isoformat()
    if isinstance(value, (str, int, float, bool)) or value is None:
        return value
    return str(value)


def analyze(source: Path) -> tuple[dict[str, Any], bytes]:
    raw = source.read_bytes()
    if len(raw) < 4 or len(raw) > MAX_FILE_SIZE:
        raise ValueError("Workbook must be between 4 bytes and 15 MB.")
    if not raw.startswith(b"PK"):
        raise ValueError("Only an .xlsx workbook is supported.")

    values = load_workbook(source, read_only=True, data_only=True)
    formulas = load_workbook(source, read_only=True, data_only=False)
    try:
        by_name = {sheet.title.strip().casefold(): sheet for sheet in values.worksheets}
        by_formula = {sheet.title.strip().casefold(): sheet for sheet in formulas.worksheets}
        missing = sorted(REQUIRED_SHEETS - by_name.keys())
        if missing:
            raise ValueError("Missing required worksheets: " + ", ".join(missing))

        sheets: list[dict[str, Any]] = []
        for name, sheet in by_name.items():
            formula_sheet = by_formula[name]
            rows: list[dict[str, Any]] = []
            value_rows = sheet.iter_rows()
            formula_rows = formula_sheet.iter_rows()
            for row_number, (row, formula_row) in enumerate(zip(value_rows, formula_rows), start=1):
                cells: list[dict[str, Any]] = []
                for column, (cell, formula_cell) in enumerate(zip(row, formula_row), start=1):
                    cached = cell.value
                    formula = formula_cell.value
                    if cached is None and formula is None:
                        continue
                    cells.append({
                        "column": cell.column_letter,
                        "value": json_value(cached),
                        "formula": formula if isinstance(formula, str) and formula.startswith("=") else None,
                    })
                if cells:
                    rows.append({"source_row": row_number, "cells": cells})
            sheets.append({"name": sheet.title, "rows": rows})

        manifest = {
            "format": "familyrecipes.workbook-analysis.v1",
            "source_file": source.name,
            "source_hash_sha256": hashlib.sha256(raw).hexdigest(),
            "sheets": sheets,
            "note": "Untrusted source facts only. No HouseholdId, current prices, recipe quantities, or nutrition values are inferred.",
        }
        return manifest, raw
    finally:
        values.close()
        formulas.close()


def upload_to_api(source: Path, raw: bytes) -> dict[str, Any]:
    base_url = os.environ.get("FAMILYRECIPES_API_URL", "").strip().rstrip("/")
    token = os.environ.get("FAMILYRECIPES_ACCESS_TOKEN", "").strip()
    if not base_url or not token:
        raise ValueError("Set FAMILYRECIPES_API_URL and FAMILYRECIPES_ACCESS_TOKEN before --upload.")
    endpoint = base_url if base_url.endswith("/api/imports/excel") else base_url + "/api/imports/excel"
    if not endpoint.lower().startswith("https://") and "localhost" not in endpoint.lower() and "127.0.0.1" not in endpoint.lower():
        raise ValueError("API upload requires HTTPS outside localhost.")

    boundary = "----FamilyRecipes" + uuid.uuid4().hex
    filename = source.name.replace('"', "")
    body = (
        f"--{boundary}\r\n"
        f'Content-Disposition: form-data; name="file"; filename="{filename}"\r\n'
        "Content-Type: application/vnd.openxmlformats-officedocument.spreadsheetml.sheet\r\n\r\n"
    ).encode("utf-8") + raw + f"\r\n--{boundary}--\r\n".encode("ascii")
    request = urllib.request.Request(
        endpoint,
        data=body,
        headers={
            "Authorization": "Bearer " + token,
            "Content-Type": "multipart/form-data; boundary=" + boundary,
            "Accept": "application/json",
        },
        method="POST",
    )
    try:
        with urllib.request.urlopen(request, timeout=60) as response:
            payload = response.read().decode("utf-8")
            return {"http_status": response.status, "response": json.loads(payload) if payload else None}
    except urllib.error.HTTPError as error:
        detail = error.read().decode("utf-8", errors="replace")
        raise RuntimeError(f"API rejected the upload with HTTP {error.code}: {detail[:1000]}") from error


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("workbook", nargs="?", type=Path,
                        default=Path.home() / "Downloads" / "Меню на месяц 2.xlsx")
    parser.add_argument("--output", type=Path, help="Write the read-only JSON analysis manifest.")
    parser.add_argument("--upload", action="store_true", help="Upload the original workbook to the authenticated API.")
    args = parser.parse_args()
    if not args.workbook.is_file():
        parser.error(f"Workbook not found: {args.workbook}")
    try:
        manifest, raw = analyze(args.workbook)
        if args.output:
            args.output.write_text(json.dumps(manifest, ensure_ascii=False, indent=2), encoding="utf-8")
            print(f"Analysis written to {args.output}")
        else:
            print(json.dumps({key: value for key, value in manifest.items() if key != "sheets"} | {
                "worksheets": [{"name": item["name"], "rows": len(item["rows"])} for item in manifest["sheets"]]
            }, ensure_ascii=False, indent=2))
        if args.upload:
            print(json.dumps(upload_to_api(args.workbook, raw), ensure_ascii=False, indent=2))
        return 0
    except (OSError, ValueError, RuntimeError, KeyError) as error:
        print(f"Import preparation failed: {error}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    raise SystemExit(main())
