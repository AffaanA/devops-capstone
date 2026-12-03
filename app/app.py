from flask import Flask, jsonify
import os, random, time

app = Flask(__name__)

@app.route("/")
def home():
    return jsonify(message="DevOps capstone running", version=os.getenv("APP_VERSION", "dev"))

@app.route("/health")
def health():
    return jsonify(status="ok"), 200

@app.route("/slow")
def slow():
    time.sleep(random.uniform(0.1, 1.5))   # gives us latency to see in Grafana later
    return jsonify(message="slow response")

@app.route("/error")
def error():
    return jsonify(error="simulated failure"), 500   # lets us trigger alerts later

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
