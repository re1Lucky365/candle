import json
import sqlite3
from pathlib import Path

import pytest

import pipelines.ingest_yt_sponsors as pipeline


@pytest.fixture
def isolated_hub(tmp_path, monkeypatch):
    schemas_dir = tmp_path / "schemas"
    staging_dir = tmp_path / "data" / "staging"
    store_dir = tmp_path / "data" / "store"
    for path in (schemas_dir, staging_dir, store_dir):
        path.mkdir(parents=True)

    real_schemas = Path(__file__).resolve().parent.parent / "schemas"
    for schema_file in real_schemas.glob("*.json"):
        (schemas_dir / schema_file.name).write_text(
            schema_file.read_text(encoding="utf-8"), encoding="utf-8"
        )

    monkeypatch.setattr(pipeline, "SCHEMA_DIR", schemas_dir)
    monkeypatch.setattr(pipeline, "STAGING_DIR", staging_dir)
    monkeypatch.setattr(pipeline, "STORE_DIR", store_dir)
    return staging_dir, store_dir


def test_all_four_domains_route_and_deduplicate(isolated_hub):
    staging_dir, store_dir = isolated_hub
    records = [
        {"channel_id": "UC_1", "channel_title": "Alpha"},
        {"sponsor_id": "SP_1", "sponsor_name": "Beta"},
        {"production_id": "HW_1", "title": "Gamma"},
        {
            "credential_id": "MK-01",
            "credential_category": "master_key",
            "subject_id": "re1Lucky365",
            "subject_domain": "system_operator",
            "grant_code": "ROOT_SEAL",
            "key_fingerprint_sha256": "b" * 64,
            "issuer": "adpBetty",
            "status": "active",
        },
    ]
    (staging_dir / "mixed.json").write_text(json.dumps(records), encoding="utf-8")

    first = pipeline.run_ingestion()
    second = pipeline.run_ingestion()  # Verify idempotency

    assert sum(first.values()) == 4
    assert sum(second.values()) == 0

    conn = sqlite3.connect(store_dir / "adpbetty_yt_monitor.db")
    counts = {
        table: conn.execute(f"SELECT COUNT(*) FROM {table}").fetchone()[0]
        for table in (
            "youtube_channels",
            "youtube_sponsors",
            "hollywood_entertainment",
            "governance_credentials",
        )
    }
    conn.close()

    assert counts == {
        "youtube_channels": 1,
        "youtube_sponsors": 1,
        "hollywood_entertainment": 1,
        "governance_credentials": 1,
    }


def test_unroutable_record_is_rejected(isolated_hub):
    staging_dir, _ = isolated_hub
    (staging_dir / "unknown.json").write_text(json.dumps({"note": "no domain key"}), encoding="utf-8")

    with pytest.raises(ValueError):
        pipeline.run_ingestion()
