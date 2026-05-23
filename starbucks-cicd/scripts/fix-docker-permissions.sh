#!/bin/bash
# ─────────────────────────────────────────────────────────
#  fix-docker-permissions.sh
#  Resolves: "Got permission denied while trying to connect
#             to the Docker daemon socket at /var/run/docker.sock"
#
#  This is one of the most common real-world issues when
#  integrating Docker with Jenkins.
#
#  Run as root:  sudo bash fix-docker-permissions.sh
# ─────────────────────────────────────────────────────────

set -e
echo "═══════════════════════════════════════════════"
echo "  Fixing Docker socket permissions for Jenkins"
echo "═══════════════════════════════════════════════"

# ── Check Docker group exists ──────────────────────────────
if ! getent group docker > /dev/null; then
    echo "Creating docker group..."
    groupadd docker
fi

# ── Add jenkins to docker group ────────────────────────────
echo "Adding jenkins user to docker group..."
usermod -aG docker jenkins

# ── Fix socket ownership & permissions ────────────────────
echo "Setting /var/run/docker.sock permissions..."
chown root:docker /var/run/docker.sock
chmod 660 /var/run/docker.sock

# ── Verify ─────────────────────────────────────────────────
echo ""
echo "Current docker.sock permissions:"
ls -la /var/run/docker.sock

echo ""
echo "Groups for jenkins user:"
groups jenkins || id jenkins

# ── Restart Jenkins ────────────────────────────────────────
echo ""
echo "Restarting Jenkins to apply group changes..."
systemctl restart jenkins

# Wait and verify Jenkins is running
sleep 5
if systemctl is-active --quiet jenkins; then
    echo "✅ Jenkins restarted successfully."
else
    echo "⚠  Jenkins may not have restarted cleanly. Check: sudo systemctl status jenkins"
fi

echo ""
echo "═══════════════════════════════════════════════"
echo "  Done! Jenkins can now access Docker."
echo "  Test by running a pipeline that calls 'docker ps'"
echo "═══════════════════════════════════════════════"
