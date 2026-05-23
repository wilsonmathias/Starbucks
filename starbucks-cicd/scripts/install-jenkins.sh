#!/bin/bash
# ─────────────────────────────────────────────────────────
#  install-jenkins.sh
#  Installs Jenkins LTS on Ubuntu 20.04 / 22.04
#  Run as root or with sudo:  sudo bash install-jenkins.sh
# ─────────────────────────────────────────────────────────

set -e  # Exit on any error
echo "═══════════════════════════════════════"
echo "  Jenkins LTS Installer for Ubuntu"
echo "═══════════════════════════════════════"

# ── 1. Update system packages ─────────────────────────────
echo "[1/6] Updating system packages..."
apt-get update -y
apt-get upgrade -y

# ── 2. Install Java 17 (Jenkins requires Java 11+) ────────
echo "[2/6] Installing OpenJDK 17..."
apt-get install -y openjdk-17-jdk
java -version

# Set JAVA_HOME
echo "JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64" >> /etc/environment
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64

# ── 3. Add Jenkins APT repository ─────────────────────────
echo "[3/6] Adding Jenkins repository..."
curl -fsSL https://pkg.jenkins.io/debian-stable/jenkins.io-2023.key \
    | tee /usr/share/keyrings/jenkins-keyring.asc > /dev/null

echo "deb [signed-by=/usr/share/keyrings/jenkins-keyring.asc] \
    https://pkg.jenkins.io/debian-stable binary/" \
    | tee /etc/apt/sources.list.d/jenkins.list > /dev/null

apt-get update -y

# ── 4. Install Jenkins ─────────────────────────────────────
echo "[4/6] Installing Jenkins..."
apt-get install -y jenkins

# ── 5. Start & enable Jenkins service ─────────────────────
echo "[5/6] Starting Jenkins service..."
systemctl start jenkins
systemctl enable jenkins
systemctl status jenkins --no-pager

# ── 6. Allow port 8080 through firewall ────────────────────
echo "[6/6] Opening firewall port 8080..."
ufw allow 8080 2>/dev/null || true
ufw allow OpenSSH 2>/dev/null || true

# ── Print initial admin password ──────────────────────────
echo ""
echo "═══════════════════════════════════════════════════"
echo "  ✅ Jenkins installed successfully!"
echo "  Open: http://$(curl -s ifconfig.me 2>/dev/null || echo 'YOUR_SERVER_IP'):8080"
echo ""
echo "  Initial Admin Password:"
cat /var/lib/jenkins/secrets/initialAdminPassword
echo ""
echo "═══════════════════════════════════════════════════"
