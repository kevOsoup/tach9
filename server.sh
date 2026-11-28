#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PORT=8000
PID_FILE="$ROOT/.local-server.pid"
LOG_FILE="$ROOT/.local-server.log"
URL="http://localhost:$PORT"

usage() {
  echo "Usage: $0 {start|stop|status}"
}

is_running() {
  [[ -f "$PID_FILE" ]] || return 1
  server_pid="$(cat "$PID_FILE")"
  [[ "$server_pid" =~ ^[1-9][0-9]*$ ]] || return 1
  # A stale PID file must never cause us to stop an unrelated process.
  local command
  command="$(ps -ww -p "$server_pid" -o args= 2>/dev/null)" || return 1
  [[ "$command" == *" -m http.server $PORT --bind 127.0.0.1 --directory $ROOT" ]]
}

if [[ $# -gt 1 ]]; then
  usage >&2
  exit 1
fi

case "${1:-help}" in
  start)
    if is_running; then
      echo "Server is already running at $URL (PID $server_pid)."
      exit 0
    fi
    rm -f "$PID_FILE"
    if ! command -v python3 >/dev/null 2>&1; then
      echo "Python 3 is required to start the local server." >&2
      exit 1
    fi
    # Detach from the launching terminal so the server survives its exit.
    if ! python3 - "$ROOT" "$PORT" "$PID_FILE" "$LOG_FILE" <<'PY'
from pathlib import Path
import subprocess
import sys
import time

root, port, pid_file, log_file = sys.argv[1:]
with open(log_file, 'w') as log:
    server = subprocess.Popen(
        [sys.executable, '-u', '-m', 'http.server', port,
         '--bind', '127.0.0.1', '--directory', root],
        stdin=subprocess.DEVNULL, stdout=log, stderr=log,
        start_new_session=True,
    )
for _ in range(50):
    if server.poll() is not None:
        raise SystemExit(1)
    if 'Serving HTTP on ' in Path(log_file).read_text():
        Path(pid_file).write_text(str(server.pid) + '\n')
        break
    time.sleep(0.1)
else:
    server.terminate()
    server.wait()
    print('Timed out waiting for the server to start.', file=sys.stderr)
    raise SystemExit(1)
PY
    then
      rm -f "$PID_FILE"
      echo "Could not start the server. Check whether port $PORT is already in use." >&2
      cat "$LOG_FILE" >&2
      exit 1
    fi
    echo "Server started at $URL (PID $(cat "$PID_FILE"))."
    echo "Log: $LOG_FILE"
    ;;
  stop)
    if ! is_running; then
      rm -f "$PID_FILE"
      echo "Server is not running."
      exit 0
    fi
    kill "$server_pid"
    for ((i = 0; i < 30; i++)); do
      if ! is_running; then
        rm -f "$PID_FILE"
        echo "Server stopped."
        exit 0
      fi
      sleep 0.1
    done
    echo "Server did not stop. See $LOG_FILE." >&2
    exit 1
    ;;
  status)
    if is_running; then
      echo "Server is running at $URL (PID $server_pid)."
    else
      echo "Server is not running."
      exit 1
    fi
    ;;
  help|-h|--help)
    usage
    ;;
  *)
    usage >&2
    exit 1
    ;;
esac
