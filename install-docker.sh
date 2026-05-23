#!/bin/bash
# ─────────────────────────────────────────────────────────
#  install-docker.sh
#  Installs Docker Engine on Ubuntu 20.04 / 22.04
#  and adds Jenkins user to the docker group.
#  Run as root or with sudo:  sudo bash install-docker.sh
# ─────────────────────────────────────────────────────────

set -e
echo "═══════════════════════════════════════"
echo "  Docker Engine Installer for Ubuntu"
echo "═══════════════════════════════════════"

# ── 1. Remove old conflicting packages ────────────────────
echo "[1/6] Removing old Docker versions (if any)..."
apt-get remove -y docker docker-engine docker.io containerd runc 2>/dev/null || true

# ── 2. Install prerequisites ───────────────────────────────
echo "[2/6] Installing prerequisites..."
apt-get update -y
apt-get install -y \
    ca-certificates \
    curl \
    gnupg \
    lsb-release

# ── 3. Add Docker's official GPG key ──────────────────────
echo "[3/6] Adding Docker GPG key..."
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg \
    | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
chmod a+r /etc/apt/keyrings/docker.gpg

# ── 4. Set up Docker repository ───────────────────────────
echo "[4/6] Adding Docker repository..."
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
  https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "$VERSION_CODENAME") stable" \
  | tee /etc/apt/sources.list.d/docker.list > /dev/null

apt-get update -y

# ── 5. Install Docker Engine ───────────────────────────────
echo "[5/6] Installing Docker Engine..."
apt-get install -y \
    docker-ce \
    docker-ce-cli \
    containerd.io \
    docker-buildx-plugin \
    docker-compose-plugin

# Start and enable Docker
systemctl start docker
systemctl enable docker

docker --version

# ── 6. Fix /var/run/docker.sock permissions ────────────────
# This is THE most common Jenkins + Docker issue.
# Jenkins runs as the 'jenkins' user and needs access to the Docker socket.
echo "[6/6] Fixing Docker socket permissions for Jenkins..."

# Add jenkins user to the docker group
usermod -aG docker jenkins

# Set socket group and permissions
chown root:docker /var/run/docker.sock
chmod 660 /var/run/docker.sock

# Restart Jenkins so the new group membership takes effect
systemctl restart jenkins || true

echo ""
echo "═══════════════════════════════════════════════════"
echo "  ✅ Docker installed successfully!"
docker --version
echo ""
echo "  jenkins user added to docker group."
echo "  /var/run/docker.sock permissions fixed."
echo ""
echo "  ⚠  If Jenkins was running, it has been restarted."
echo "     Group changes take effect on next login/restart."
echo "═══════════════════════════════════════════════════"
