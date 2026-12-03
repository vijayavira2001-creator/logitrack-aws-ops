import json
import logging
import os
import uuid

import boto3
import psycopg2
from flask import Flask, jsonify, request

APP_VERSION = os.environ.get("APP_VERSION", "v1")
SECRET_NAME = os.environ["DB_SECRET_NAME"]
REGION = os.environ.get("AWS_REGION", "ap-south-1")
LEAK_CONNECTIONS = os.environ.get("LEAK_CONNECTIONS", "false").lower() == "true"
BREAK_TRACKING = os.environ.get("BREAK_TRACKING", "false").lower() == "true"

os.makedirs("/var/log/logitrack", exist_ok=True)
logging.basicConfig(
    filename="/var/log/logitrack/app.log",
    level=logging.INFO,
    format="%(asctime)s %(levelname)s %(message)s",
)
log = logging.getLogger("logitrack")

app = Flask(__name__)
_db_config = None
_leaked = []


def get_db_config():
    global _db_config
    if _db_config is None:
        client = boto3.client("secretsmanager", region_name=REGION)
        secret = client.get_secret_value(SecretId=SECRET_NAME)
        _db_config = json.loads(secret["SecretString"])
    return _db_config


def get_conn():
    cfg = get_db_config()
    conn = psycopg2.connect(
        host=cfg["host"],
        port=cfg["port"],
        dbname=cfg["dbname"],
        user=cfg["username"],
        password=cfg["password"],
        connect_timeout=5,
    )
    if LEAK_CONNECTIONS:
        _leaked.append(conn)  # INC-002: connections never closed
    return conn


def release(conn):
    if not LEAK_CONNECTIONS:
        conn.close()


def init_db():
    conn = get_conn()
    cur = conn.cursor()
    cur.execute(
        """
        CREATE TABLE IF NOT EXISTS shipments (
            id TEXT PRIMARY KEY,
            origin TEXT NOT NULL,
            destination TEXT NOT NULL,
            status TEXT NOT NULL DEFAULT 'CREATED',
            created_at TIMESTAMP DEFAULT now()
        )
        """
    )
    cur.execute(
        """
        CREATE TABLE IF NOT EXISTS scan_events (
            id SERIAL PRIMARY KEY,
            shipment_id TEXT NOT NULL,
            hub TEXT NOT NULL,
            event TEXT NOT NULL,
            scanned_at TIMESTAMP DEFAULT now()
        )
        """
    )
    conn.commit()
    cur.close()
    release(conn)


@app.route("/health")
def health():
    try:
        conn = get_conn()
        cur = conn.cursor()
        cur.execute("SELECT 1")
        cur.close()
        release(conn)
        return jsonify(status="ok", version=APP_VERSION), 200
    except Exception as e:
        log.error("health check failed: %s", e)
        return jsonify(status="unhealthy", error=str(e)), 500


@app.route("/shipments", methods=["POST"])
def create_shipment():
    data = request.get_json(force=True)
    shipment_id = "SHP" + uuid.uuid4().hex[:8].upper()
    try:
        conn = get_conn()
        cur = conn.cursor()
        cur.execute(
            "INSERT INTO shipments (id, origin, destination) VALUES (%s, %s, %s)",
            (shipment_id, data["origin"], data["destination"]),
        )
        conn.commit()
        cur.close()
        release(conn)
        log.info("shipment created id=%s", shipment_id)
        return jsonify(id=shipment_id, status="CREATED"), 201
    except Exception as e:
        log.error("create_shipment failed: %s", e)
        return jsonify(error=str(e)), 500


@app.route("/track/<shipment_id>")
def track(shipment_id):
    if BREAK_TRACKING:
        # INC-004: simulated bad release
        log.error("track failed for %s: simulated bug in %s", shipment_id, APP_VERSION)
        return jsonify(error="internal error"), 500
    try:
        conn = get_conn()
        cur = conn.cursor()
        cur.execute("SELECT id, origin, destination, status FROM shipments WHERE id=%s", (shipment_id,))
        row = cur.fetchone()
        if not row:
            cur.close()
            release(conn)
            return jsonify(error="not found"), 404
        cur.execute(
            "SELECT hub, event, scanned_at FROM scan_events WHERE shipment_id=%s ORDER BY scanned_at",
            (shipment_id,),
        )
        events = [{"hub": h, "event": e, "time": str(t)} for h, e, t in cur.fetchall()]
        cur.close()
        release(conn)
        return jsonify(id=row[0], origin=row[1], destination=row[2], status=row[3], events=events)
    except Exception as e:
        log.error("track failed: %s", e)
        return jsonify(error=str(e)), 500


@app.route("/scan", methods=["POST"])
def scan():
    data = request.get_json(force=True)
    try:
        conn = get_conn()
        cur = conn.cursor()
        cur.execute(
            "INSERT INTO scan_events (shipment_id, hub, event) VALUES (%s, %s, %s)",
            (data["shipment_id"], data["hub"], data["event"]),
        )
        cur.execute("UPDATE shipments SET status=%s WHERE id=%s", (data["event"], data["shipment_id"]))
        conn.commit()
        cur.close()
        release(conn)
        log.info("scan shipment=%s hub=%s event=%s", data["shipment_id"], data["hub"], data["event"])
        return jsonify(ok=True), 200
    except Exception as e:
        log.error("scan failed: %s", e)
        return jsonify(error=str(e)), 500


try:
    init_db()
except Exception as e:
    log.error("init_db failed: %s", e)


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8080)