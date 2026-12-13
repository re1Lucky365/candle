#!/usr/bin/env python3
"""adpBetty ingestion pipeline for the yt-sponsor-monitor-hub.

Every staging file is a JSON array, a single JSON object, or JSONL. Each
record is routed to one of four entity domains, validated against that
domain's schema, and written to SQLite plus a per-domain JSONL audit log.

`record_id` is a content hash of the record (excluding the fields this
pipeline generates), so re-running an ingestion is idempotent: the same
record never lands twice.
"""

from __future__ import annotations

import csv
import hashlib
import json
import sqlite3
from datetime import datetime, timezone
from pathlib import Path

from jsonschema import Draft202012Validator, FormatChecker

ROOT_DIR = Path(__file__).resolve().parent.parent
SCHEMA_DIR = ROOT_DIR / "schemas"
STAGING_DIR = ROOT_DIR / "data" / "staging"
STORE_DIR = ROOT_DIR / "data" / "store"

DB_FILENAME = "adpbetty_yt_monitor.db"
PIPELINE_TAG = "adpBetty"
GOVERNANCE_DOMAIN = "governance_credentials"
GENERATED_FIELDS = ("record_id", "pipeline_tag", "ingested_at")

GOVERNANCE_DDL = """
CREATE TABLE IF NOT EXISTS governance_credentials (
    record_id TEXT PRIMARY KEY,
    credential_id TEXT NOT NULL,
    credential_category TEXT NOT NULL,
    subject_id TEXT NOT NULL,
    subject_domain TEXT NOT NULL,
    grant_code TEXT NOT NULL,
    key_fingerprint_sha256 TEXT,
    scope TEXT,
    issuer TEXT NOT NULL,
    expires_at TEXT,
    status TEXT NOT NULL,
    pipeline_tag TEXT NOT NULL,
    ingested_at TEXT NOT NULL
);

CREATE VIEW IF NOT EXISTS governance_domain_summary AS
SELECT
    subject_domain,
    credential_category,
    COUNT(record_id) AS total_credentials,
    SUM(CASE WHEN status = 'active' THEN 1 ELSE 0 END) AS active_count,
    SUM(CASE WHEN status IN ('revoked', 'suspended', 'expired') THEN 1 ELSE 0 END) AS inactive_count
FROM governance_credentials
GROUP BY subject_domain, credential_category;
"""

# Domains that keep their full record in a JSON payload column.
DOMAINS = {
    "youtube_channel": {
        "schema": "youtube_channel.schema.json",
        "table": "youtube_channels",
        "jsonl": "youtube_channels.jsonl",
    },
    "youtube_sponsor": {
        "schema": "youtube_sponsor.schema.json",
        "table": "youtube_sponsors",
        "jsonl": "youtube_sponsors.jsonl",
    },
    "hollywood_entertainment": {
        "schema": "hollywood_entertainment.schema.json",
        "table": "hollywood_entertainment",
        "jsonl": "hollywood_entertainment.jsonl",
    },
}

PAYLOAD_TABLE_DDL = """
CREATE TABLE IF NOT EXISTS {table} (
    record_id TEXT PRIMARY KEY,
    payload TEXT NOT NULL,
    pipeline_tag TEXT NOT NULL,
    ingested_at TEXT NOT NULL
);
"""


def content_hash(record):
    """Stable sha256 over the record's own content, ignoring generated fields."""
    payload = {k: v for k, v in record.items() if k not in GENERATED_FIELDS}
    blob = json.dumps(payload, sort_keys=True, separators=(",", ":"), ensure_ascii=False)
    return hashlib.sha256(blob.encode("utf-8")).hexdigest()


def normalize(record):
    """Fill in the fields the pipeline owns, leaving supplied values intact."""
    out = dict(record)
    out.setdefault("record_id", content_hash(record))
    out.setdefault("pipeline_tag", PIPELINE_TAG)
    out.setdefault("ingested_at", datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"))
    return out


def route_record(record):
    if "credential_id" in record and "credential_category" in record:
        return GOVERNANCE_DOMAIN
    if "channel_id" in record:
        return "youtube_channel"
    if "sponsor_id" in record:
        return "youtube_sponsor"
    if "production_id" in record:
        return "hollywood_entertainment"
    raise ValueError(f"record matches no known domain: {record.get('record_id', '<unknown>')}")


def iter_staging_records():
    for path in sorted(STAGING_DIR.glob("*.json")):
        payload = json.loads(path.read_text(encoding="utf-8"))
        if isinstance(payload, list):
            yield from payload
        else:
            yield payload
    for path in sorted(STAGING_DIR.glob("*.jsonl")):
        for line in path.read_text(encoding="utf-8").splitlines():
            if line.strip():
                yield json.loads(line)


def append_jsonl(path, record):
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("a", encoding="utf-8") as fh:
        fh.write(json.dumps(record, sort_keys=True) + "\n")


def load_validator(filename):
    schema = json.loads((SCHEMA_DIR / filename).read_text(encoding="utf-8"))
    return Draft202012Validator(schema, format_checker=FormatChecker())


def ingest_governance(conn, validator, record):
    validator.validate(record)
    with conn:
        cur = conn.execute(
            """
            INSERT OR IGNORE INTO governance_credentials
            (record_id, credential_id, credential_category, subject_id, subject_domain,
             grant_code, key_fingerprint_sha256, scope, issuer, expires_at, status,
             pipeline_tag, ingested_at)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            """,
            (
                record["record_id"],
                record["credential_id"],
                record["credential_category"],
                record["subject_id"],
                record["subject_domain"],
                record["grant_code"],
                record.get("key_fingerprint_sha256", ""),
                record.get("scope", "read_only"),
                record["issuer"],
                record.get("expires_at", ""),
                record["status"],
                record["pipeline_tag"],
                record["ingested_at"],
            ),
        )
    if cur.rowcount != 1:
        return 0
    append_jsonl(STORE_DIR / "governance_credentials.jsonl", record)
    return 1


def ingest_payload(conn, domain, validator, record):
    validator.validate(record)
    table = DOMAINS[domain]["table"]
    with conn:
        cur = conn.execute(
            f"INSERT OR IGNORE INTO {table} (record_id, payload, pipeline_tag, ingested_at) "
            "VALUES (?, ?, ?, ?)",
            (
                record["record_id"],
                json.dumps(record, sort_keys=True),
                record["pipeline_tag"],
                record["ingested_at"],
            ),
        )
    if cur.rowcount != 1:
        return 0
    append_jsonl(STORE_DIR / DOMAINS[domain]["jsonl"], record)
    return 1


def write_summary_csv(conn):
    query = (
        "SELECT subject_domain, credential_category, total_credentials, "
        "active_count, inactive_count FROM governance_domain_summary "
        "ORDER BY subject_domain, credential_category"
    )
    cursor = conn.execute(query)
    columns = [column[0] for column in cursor.description]
    path = STORE_DIR / "governance_domain_summary.csv"
    with path.open("w", newline="", encoding="utf-8") as fh:
        writer = csv.writer(fh)
        writer.writerow(columns)
        writer.writerows(cursor.fetchall())


def write_manifest():
    manifest = STORE_DIR / "MANIFEST.sha256"
    lines = []
    for path in sorted(STORE_DIR.iterdir()):
        if path.name == manifest.name or not path.is_file():
            continue
        lines.append(f"{hashlib.sha256(path.read_bytes()).hexdigest()}  {path.name}")
    manifest.write_text("\n".join(lines) + ("\n" if lines else ""), encoding="utf-8")


def run_ingestion():
    """Ingest every staging record. Returns the number inserted per domain."""
    STORE_DIR.mkdir(parents=True, exist_ok=True)
    inserted = {GOVERNANCE_DOMAIN: 0, **{domain: 0 for domain in DOMAINS}}
    governance_validator = load_validator("governance_credentials.schema.json")
    validators = {domain: load_validator(spec["schema"]) for domain, spec in DOMAINS.items()}

    conn = sqlite3.connect(STORE_DIR / DB_FILENAME)
    try:
        conn.executescript(GOVERNANCE_DDL)
        for spec in DOMAINS.values():
            conn.execute(PAYLOAD_TABLE_DDL.format(table=spec["table"]))
        conn.commit()

        for record in iter_staging_records():
            record = normalize(record)
            domain = route_record(record)
            if domain == GOVERNANCE_DOMAIN:
                inserted[domain] += ingest_governance(conn, governance_validator, record)
            else:
                inserted[domain] += ingest_payload(conn, domain, validators[domain], record)

        write_summary_csv(conn)
    finally:
        conn.close()

    write_manifest()
    return inserted


def main():
    print(json.dumps(run_ingestion(), indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
