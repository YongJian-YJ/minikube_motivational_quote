from flask import Flask, render_template, Response
import random
from prometheus_client import Counter, generate_latest, CONTENT_TYPE_LATEST

app = Flask(__name__)

# Prometheus metrics
QUOTE_REQUESTS = Counter('quote_requests_total', 'Total number of quotes requested')

quotes = [
    "Believe you can and you're halfway there. – Theodore Roosevelt",
    "Do what you can, with what you have, where you are. – Theodore Roosevelt",
    "Success is not final, failure is not fatal: It is the courage to continue that counts. – Winston Churchill",
    "The only way to do great work is to love what you do. – Steve Jobs",
    "Don't watch the clock; do what it does. Keep going. – Sam Levenson",
    "You are never too old to set another goal or to dream a new dream. – C.S. Lewis",
    "Keep your face always toward the sunshine—and shadows will fall behind you. – Walt Whitman"
]

@app.route("/")
def home():
    QUOTE_REQUESTS.inc()  # increment Prometheus counter
    quote = random.choice(quotes)
    return render_template("index.html", quote=quote)

@app.route("/metrics")
def metrics():
    return Response(generate_latest(), mimetype=CONTENT_TYPE_LATEST)

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)

