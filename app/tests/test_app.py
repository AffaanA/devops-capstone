import sys, os
sys.path.insert(0, os.path.dirname(os.path.dirname(__file__)))
from app import app

def test_health():
    client = app.test_client()
    res = client.get("/health")
    assert res.status_code == 200
    assert res.get_json()["status"] == "ok"
