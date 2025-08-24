#!/usr/bin/env bash

# -- Exit immeditately on failures --
set -Eeuo pipefail

# --- go to the script's folder (so relative paths work) ---
cd "$(dirname "$0")"

echo "Checking folder for virtual environment."
if [[ -d "venv" ]]; then
  echo "Setting up virtual environment..."
else
  echo "Virtual environment not found. Creating..."
  python3 -m venv venv
fi

# shellcheck disable=SC1091
source venv/bin/activate

# Install requirements if the file exists
if [[ -f requirements.txt ]]; then
  echo "Installing required packages..."
  python -m pip install --upgrade pip
  python -m pip install -r requirements.txt
fi

HOST="0.0.0.0"
PORT="1502"
CLIENT_HOST="127.0.0.1"

# --- start server in the background with logs ---
mkdir -p logs
echo "Starting server on ${HOST}:${PORT}..."
python examples/server_async.py --comm tcp --host "$HOST" --port "$PORT" -l debug \
  >"logs/server.err" 2>"logs/server.out" &

SERVER_PID=$!
echo "Server PID: $SERVER_PID"

cleanup() {
  echo "Stopping..."
  # kill background server if still running
  if ps -p "$SERVER_PID" >/dev/null 2>&1; then
    kill "$SERVER_PID" || true
    wait "$SERVER_PID" 2>/dev/null || true
  fi
  deactivate || true
}
trap cleanup EXIT INT TERM

# --- wait for server port to be ready ---
echo "Waiting for server to accept connections..."
sleep 2

# --- run client every 10 seconds until you Ctrl-C ---
echo "Starting client loop (every 10s). Press Ctrl-C to stop."
while true; do
  python examples/client_sync.py --comm tcp --host "$CLIENT_HOST" --port "$PORT" -l debug \
    | sed -e "s/^/[$(date +'%F %T')] /"
  sleep 10
done
