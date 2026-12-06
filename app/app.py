import os

from flask import Flask, jsonify
from redis import Redis
from redis.exceptions import RedisError

app = Flask(__name__)

# Redis connection configuration
REDIS_HOST = os.getenv("REDIS_HOST", "redis")
REDIS_PORT = int(os.getenv("REDIS_PORT", "6379"))

redis_client = Redis(
    host=REDIS_HOST,
    port=REDIS_PORT,
    decode_responses=True,
    socket_connect_timeout=2,
    socket_timeout=2
)


@app.route("/", methods=["GET"])
def visit():
    try:
        count = redis_client.incr("visits")

        return jsonify({
            "message": "Welcome to the persistent visit counter!",
            "visits": count
        }), 200

    except RedisError:
        return jsonify({
            "error": "Redis is currently unavailable"
        }), 503


@app.route("/count", methods=["GET"])
def get_count():
    try:
        count = redis_client.get("visits")

        return jsonify({
            "visits": int(count or 0)
        }), 200

    except RedisError:
        return jsonify({
            "error": "Redis is currently unavailable"
        }), 503


@app.route("/health", methods=["GET"])
def health():
    try:
        redis_client.ping()

        return jsonify({
            "status": "healthy",
            "redis": "connected",
            "redis_host": REDIS_HOST
        }), 200

    except RedisError:
        return jsonify({
            "status": "unhealthy",
            "redis": "disconnected"
        }), 503


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)