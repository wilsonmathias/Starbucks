# ☕ Starbucks App — CI/CD Pipeline with Jenkins & Docker

A fully automated **commit-to-deployment** CI/CD pipeline for a containerized Node.js application. Every `git push` triggers CI (build + push Docker image) and CD (pull + deploy) automatically — zero manual intervention.

---

## 📁 Project Structure

```
starbucks-cicd/
├── app/                        ← Node.js Application
│   ├── server.js               ← Express entry point
│   ├── package.json
│   ├── Dockerfile              ← Multi-stage Docker build
│   ├── .dockerignore
│   ├── routes/
│   │   ├── menu.js             ← GET /menu
│   │   └── order.js            ← POST /order
│   └── public/
│       └── index.html          ← Starbucks-themed frontend
│
├── jenkins/
│   ├── Jenkinsfile.ci          ← CI Pipeline (build + push)
│   └── Jenkinsfile.cd          ← CD Pipeline (pull + deploy)
│
├── scripts/
│   ├── install-jenkins.sh      ← Jenkins installation script
│   ├── install-docker.sh       ← Docker installation + permission fix
│   └── fix-docker-permissions.sh ← Standalone permission fixer
│
└── README.md
```

---

## 🛠 Tech Stack

| Tool | Version | Purpose |
|------|---------|---------|
| Node.js | 16.x | Application runtime |
| Express | 4.x | Web framework |
| Docker | Latest | Containerization |
| Jenkins | LTS | CI/CD automation |
| GitHub | — | Source control + webhook trigger |
| Docker Hub | — | Container registry |
| Ubuntu | 20.04/22.04 | Host OS |

---

## 🚀 Setup Guide (Step by Step)

### Prerequisites
- A Linux server (Ubuntu 20.04/22.04) — local VM or cloud (EC2, DigitalOcean, etc.)
- A GitHub account and this repo pushed to GitHub
- A Docker Hub account (free at hub.docker.com)
- Port 8080 (Jenkins) and 3000 (App) open on the server

---

### Step 1 — Install Jenkins

```bash
# SSH into your server
ssh user@your-server-ip

# Download and run the installer
wget -O install-jenkins.sh https://raw.githubusercontent.com/YOUR_USERNAME/starbucks-cicd/main/scripts/install-jenkins.sh
sudo bash install-jenkins.sh
```

Or manually copy the script and run:
```bash
sudo bash scripts/install-jenkins.sh
```

Visit `http://YOUR_SERVER_IP:8080` — you'll see the Jenkins unlock page.
Copy the initial admin password printed by the script.

---

### Step 2 — Install Docker

```bash
sudo bash scripts/install-docker.sh
```

This installs Docker AND fixes the `/var/run/docker.sock` permission issue automatically.

---

### Step 3 — Configure Jenkins

#### 3a. Install Required Plugins

Go to **Manage Jenkins → Plugins → Available** and install:

- ✅ **Git plugin** (usually pre-installed)
- ✅ **GitHub Integration Plugin**
- ✅ **NodeJS Plugin**
- ✅ **Docker Pipeline**
- ✅ **Credentials Binding Plugin**
- ✅ **Pipeline** (usually pre-installed)

#### 3b. Configure Node.js

Go to **Manage Jenkins → Tools → NodeJS installations → Add NodeJS**

| Field | Value |
|-------|-------|
| Name | `NodeJS-16` |
| Version | `NodeJS 16.20.2` |
| Install automatically | ✅ checked |

> ⚠️ The name `NodeJS-16` must match exactly what's in the Jenkinsfile `tools { nodejs 'NodeJS-16' }`.

#### 3c. Add Docker Hub Credentials

Go to **Manage Jenkins → Credentials → (global) → Add Credentials**

| Field | Value |
|-------|-------|
| Kind | Username with password |
| Username | your Docker Hub username |
| Password | your Docker Hub password or access token |
| ID | `dockerhub-credentials` |
| Description | Docker Hub credentials |

> ⚠️ The ID `dockerhub-credentials` must match exactly what's in the Jenkinsfile.

---

### Step 4 — Create the CI Pipeline

1. Click **New Item** in Jenkins
2. Name it `starbucks-ci`
3. Select **Pipeline** → OK
4. Under **Build Triggers**: check ✅ **GitHub hook trigger for GITScm polling**
5. Under **Pipeline**:
   - Definition: `Pipeline script from SCM`
   - SCM: `Git`
   - Repository URL: `https://github.com/YOUR_USERNAME/starbucks-cicd`
   - Branch: `*/main`
   - Script Path: `jenkins/Jenkinsfile.ci`
6. Save

---

### Step 5 — Create the CD Pipeline

1. Click **New Item** → name it `starbucks-cd`
2. Select **Pipeline** → OK
3. Under **Build Triggers**: check ✅ **Build after other projects are built**
   - Projects to watch: `starbucks-ci`
   - Trigger: **Trigger only if build is stable**
4. Under **Pipeline**:
   - Script Path: `jenkins/Jenkinsfile.cd`
5. Save

---

### Step 6 — Set Up GitHub Webhook

1. Go to your GitHub repo → **Settings → Webhooks → Add webhook**
2. Set:
   - Payload URL: `http://YOUR_SERVER_IP:8080/github-webhook/`
   - Content type: `application/json`
   - Events: **Just the push event**
3. Save

---

### Step 7 — Update Jenkinsfile Variables

Open `jenkins/Jenkinsfile.ci` and `jenkins/Jenkinsfile.cd` and change:

```groovy
DOCKER_HUB_USER = 'your-dockerhub-username'  // ← change this
```

---

### Step 8 — Push & Test

```bash
git add .
git commit -m "Initial commit: Starbucks CI/CD project"
git push origin main
```

Watch Jenkins automatically:
1. Trigger the CI pipeline
2. Build the Docker image
3. Push it to Docker Hub
4. Trigger the CD pipeline
5. Pull the image and deploy the container

Visit `http://YOUR_SERVER_IP:3000` — your Starbucks app is live! ☕

---

## 🔧 Troubleshooting

### ❌ `permission denied: /var/run/docker.sock`

```bash
sudo bash scripts/fix-docker-permissions.sh
```

### ❌ `npm: command not found` inside Jenkins

- Verify NodeJS is installed in **Manage Jenkins → Tools**
- The tool name in Jenkinsfile must exactly match the configured name
- Reinstall the NodeJS plugin if needed

### ❌ Docker build fails with `COPY failed`

- Make sure the Jenkinsfile `dir('app')` matches where your Dockerfile lives
- Check `.dockerignore` isn't excluding required files

### ❌ Jenkins can't reach GitHub

- Verify the webhook payload URL ends with `/github-webhook/`
- Make sure port 8080 is open: `sudo ufw allow 8080`
- Test webhook delivery in GitHub → Settings → Webhooks → Recent Deliveries

### ❌ CD pipeline: container already exists

The CD pipeline handles this automatically with `docker stop && docker rm`, but if you need to do it manually:

```bash
docker stop starbucks-app
docker rm starbucks-app
```

---

## 🌐 API Reference

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/` | Starbucks frontend |
| GET | `/health` | App health check (used by Docker + Jenkins) |
| GET | `/menu` | All menu items |
| GET | `/menu?category=Hot Coffee` | Filter by category |
| GET | `/menu/:id` | Single menu item |
| POST | `/order` | Place an order |
| GET | `/order/:orderId` | Check order status |
| GET | `/order` | All orders (admin) |

---

## 🐳 Running Locally with Docker

```bash
# Build the image
cd app
docker build -t starbucks-app .

# Run the container
docker run -d -p 3000:3000 --name starbucks-app starbucks-app

# Check health
curl http://localhost:3000/health

# View logs
docker logs starbucks-app

# Stop
docker stop starbucks-app && docker rm starbucks-app
```

---

## 📊 Pipeline Summary

```
Git Push → GitHub Webhook → Jenkins CI
                                ├── Workspace Cleanup
                                ├── Checkout Code
                                ├── npm install
                                ├── npm test
                                ├── docker build (tagged :v{N} + :latest)
                                ├── docker push → Docker Hub
                                └── Cleanup local images
                                        ↓ (on success)
                                Jenkins CD
                                ├── docker pull :latest
                                ├── docker stop (existing)
                                ├── docker rm (existing)
                                ├── docker run -d -p 3000:3000
                                └── /health check → verify live
```

---

## 🔐 Security Notes

- Docker Hub credentials are stored in **Jenkins Credentials Store** — never hardcoded in Jenkinsfiles
- The Docker container runs as a **non-root user** (`appuser`)
- The `.dockerignore` file prevents `.env` and other sensitive files from entering the image
- Use **Docker Hub Access Tokens** (not passwords) for Jenkins credentials

---

## 📝 Key DevOps Concepts Demonstrated

| Concept | Implementation |
|---------|---------------|
| CI/CD Automation | Jenkins pipelines triggered by GitHub webhooks |
| Containerization | Multi-stage Dockerfile with non-root user |
| Image Registry | Docker Hub push/pull with authenticated credentials |
| Zero-downtime deploy | Stop old → start new container pattern |
| Health checks | `/health` endpoint + Docker HEALTHCHECK instruction |
| Secret management | Jenkins Credentials Store (no plaintext secrets) |
| Build traceability | Image tagged with build number (`:v42`) |
| Idempotent scripts | All scripts safe to run multiple times |
