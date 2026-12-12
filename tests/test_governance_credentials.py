import json
import sqlite3
from pathlib import Path
import pytest
from jsonschema import ValidationError
import pipelines.ingest_yt_sponsors as pipeline


@pytest.fixture
def isolated_gov_hub(tmp_path, monkeypatch):
    schemas_dir = tmp_path / "schemas"
    staging_dir = tmp_path / "data" / "staging"
    store_dir = tmp_path / "data" / "store"
    schemas_dir.mkdir(parents=True)
    staging_dir.mkdir(parents=True)
    store_dir.mkdir(parents=True)

    real_schemas = Path(__file__).resolve().parent.parent / "schemas"
    for schema_file in real_schemas.glob("*.json"):
        (schemas_dir / schema_file.name).write_text(
            schema_file.read_text(encoding="utf-8"), encoding="utf-8"
        )

    monkeypatch.setattr(pipeline, "SCHEMA_DIR", schemas_dir)
    monkeypatch.setattr(pipeline, "STAGING_DIR", staging_dir)
    monkeypatch.setattr(pipeline, "STORE_DIR", store_dir)
    return staging_dir, store_dir


def test_master_keys_badges_permissions_licenses_ingestion(isolated_gov_hub):
    staging_dir, store_dir = isolated_gov_hub
    records = [
        {
            "credential_id": "MK-01",
            "credential_category": "master_key",
            "subject_id": "re1Lucky365",
            "subject_domain": "system_operator",
            "grant_code": "ROOT_SEAL",
            "key_fingerprint_sha256": "a" * 64,
            "issuer": "adpBetty",
            "status": "active",
        },
        {
            "credential_id": "BDG-01",
            "credential_category": "badge",
            "subject_id": "UC_001",
            "subject_domain": "youtube_channel",
            "grant_code": "VERIFIED_CREATOR",
            "issuer": "YouTube",
            "status": "active",
        },
        {
            "credential_id": "PRM-01",
            "credential_category": "permission",
            "subject_id": "SP_001",
            "subject_domain": "youtube_sponsor",
            "grant_code": "CAMPAIGN_PUBLISH",
            "issuer": "BrandCompliance",
            "status": "active",
        },
        {
            "credential_id": "LIC-01",
            "credential_category": "license",
            "subject_id": "HW_001",
            "subject_domain": "hollywood_entertainment",
            "grant_code": "MASTER_SYNC_RIGHTS",
            "issuer": "StudioLegal",
            "status": "active",
        },
    ]
    (staging_dir / "gov.json").write_text(json.dumps(records), encoding="utf-8")

    pipeline.run_ingestion()
    pipeline.run_ingestion()  # Verify idempotency

    conn = sqlite3.connect(store_dir / "adpbetty_yt_monitor.db")
    summary = conn.execute("SELECT * FROM governance_domain_summary").fetchall()
    conn.close()

    assert len(summary) == 4
    jsonl_lines = (store_dir / "governance_credentials.jsonl").read_text(encoding="utf-8").splitlines()
    assert len(jsonl_lines) == 4


def test_master_key_requires_sha256_fingerprint(isolated_gov_hub):
    staging_dir, _ = isolated_gov_hub
    invalid_mk = {
        "credential_id": "MK-MISSING-FP",
        "credential_category": "master_key",
        "subject_id": "re1Lucky365",
        "subject_domain": "system_operator",
        "grant_code": "ROOT_SEAL",
        "issuer": "adpBetty",
        "status": "active",
    }
    (staging_dir / "bad_mk.json").write_text(json.dumps(invalid_mk), encoding="utf-8")

    with pytest.raises(ValidationError):
        pipeline.run_ingestion()
