#!/bin/bash
set -e

echo "======================================"
echo " Installing Node Exporter"
echo " Amazon Linux 2023"
echo "======================================"

# 1. Create node_exporter user
echo "[*] Creating node_exporter user..."

sudo useradd --no-create-home --shell /sbin/nologin node_exporter 2>/dev/null || true

# 2. Download Node Exporter
echo "[*] Downloading Node Exporter..."

cd /tmp

curl -LO https://github.com/prometheus/node_exporter/releases/download/v1.8.2/node_exporter-1.8.2.linux-amd64.tar.gz

# 3. Extract
echo "[*] Extracting Node Exporter..."

tar -xzf node_exporter-1.8.2.linux-amd64.tar.gz

# 4. Install binary
echo "[*] Installing Node Exporter..."

sudo cp node_exporter-1.8.2.linux-amd64/node_exporter /usr/local/bin/

sudo chown node_exporter:node_exporter /usr/local/bin/node_exporter

# 5. Create systemd service
echo "[*] Creating systemd service..."

sudo tee /etc/systemd/system/node_exporter.service > /dev/null <<'EOF'
[Unit]
Description=Node Exporter
Wants=network-online.target
After=network-online.target

[Service]
User=node_exporter
Group=node_exporter
ExecStart=/usr/local/bin/node_exporter
Restart=always

[Install]
WantedBy=multi-user.target
EOF

# 6. Start Node Exporter
echo "[*] Starting Node Exporter..."

sudo systemctl daemon-reload
sudo systemctl enable --now node_exporter

# 7. Check status
echo "[*] Checking Node Exporter..."

sudo systemctl status node_exporter --no-pager

# 8. Test port 9100
echo "[*] Testing Node Exporter..."

curl http://localhost:9100/metrics | head

echo "======================================"
echo " Node Exporter Installation Completed"
echo " Port: 9100"
echo "======================================"
