#!/bin/bash
# Configure lab-runner.service override (no interactive editor needed).
# Run on the Pi: sudo ./configure_runner.sh
# Set ORCHESTRATOR_URL and RUNNER_ID (env or edit below). Installs base unit if missing.

ORCHESTRATOR_URL="${ORCHESTRATOR_URL:-http://192.168.20.95:5000}"
RUNNER_ID="${RUNNER_ID:-pi-runner-1}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LAB_DIR="${LAB_DIR:-/home/admin/lab-runner}"
AGENT_DIR="${AGENT_DIR:-$SCRIPT_DIR}"

# Install base unit if missing
if [ ! -f /etc/systemd/system/lab-runner.service ]; then
    if [ -f "$AGENT_DIR/lab-runner.service" ]; then
        cp "$AGENT_DIR/lab-runner.service" /etc/systemd/system/lab-runner.service
        echo "Installed /etc/systemd/system/lab-runner.service from $AGENT_DIR"
    elif [ -f "$LAB_DIR/lab-runner.service" ]; then
        cp "$LAB_DIR/lab-runner.service" /etc/systemd/system/lab-runner.service
        echo "Installed /etc/systemd/system/lab-runner.service from $LAB_DIR"
    elif [ -f "$SCRIPT_DIR/lab-runner.service" ]; then
        cp "$SCRIPT_DIR/lab-runner.service" /etc/systemd/system/lab-runner.service
        echo "Installed /etc/systemd/system/lab-runner.service from $SCRIPT_DIR"
    fi
fi

# Override Environment, WorkingDirectory, and ExecStart so the service follows AGENT_DIR.
mkdir -p /etc/systemd/system/lab-runner.service.d
cat > /etc/systemd/system/lab-runner.service.d/override.conf << EOF
[Service]
Environment="ORCHESTRATOR_URL=$ORCHESTRATOR_URL"
Environment="RUNNER_ID=$RUNNER_ID"
WorkingDirectory=$AGENT_DIR
ExecStart=
ExecStart=/usr/bin/python3 $AGENT_DIR/runner_agent.py --orchestrator-url \${ORCHESTRATOR_URL} --runner-id \${RUNNER_ID}
EOF

echo "Override written to /etc/systemd/system/lab-runner.service.d/override.conf"
systemctl daemon-reload
echo "Done. Start with: sudo systemctl enable lab-runner && sudo systemctl start lab-runner"
