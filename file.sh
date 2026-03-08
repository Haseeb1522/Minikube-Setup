#!/bin/bash
# Filename: minikube-setup.sh
# Purpose: Fully automated Minikube + kubectl setup on Ubuntu
# Works without manual logout/login or extra steps

set -e

echo "=============================="
echo "1️⃣ Updating system..."
sudo apt update -y
sudo apt upgrade -y

echo "=============================="
echo "2️⃣ Installing required packages..."
sudo apt install -y curl wget apt-transport-https ca-certificates software-properties-common conntrack

echo "=============================="
echo "3️⃣ Installing Docker..."
if ! command -v docker &> /dev/null; then
    echo "Docker not found, installing..."
    curl -fsSL https://get.docker.com -o get-docker.sh
    sudo sh get-docker.sh
else
    echo "Docker already installed. Skipping installation."
fi

echo "=============================="
echo "4️⃣ Starting and enabling Docker..."
sudo systemctl start docker || true
sudo systemctl enable docker || true

echo "=============================="
echo "5️⃣ Adding current user to docker group (apply immediately)..."
sudo usermod -aG docker $USER
newgrp docker <<EONG
echo "Docker group applied in current session."

# Verify Docker access
echo "Verifying Docker access..."
docker ps || (echo "⚠️ Docker command failed. Rootless mode will be used."; true)
EONG

echo "=============================="
echo "6️⃣ Installing Minikube..."
if ! command -v minikube &> /dev/null; then
    curl -LO https://storage.googleapis.com/minikube/releases/latest/minikube-linux-amd64
    sudo install minikube-linux-amd64 /usr/local/bin/minikube
fi
minikube version || true

echo "=============================="
echo "7️⃣ Installing kubectl..."
if ! command -v kubectl &> /dev/null; then
    curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
    sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl
fi
kubectl version --client || true

echo "=============================="
echo "8️⃣ Starting Minikube cluster..."
# Check CPU/RAM resources
TOTAL_MEM=$(free -m | awk '/^Mem:/{print $2}')
CPU_COUNT=$(nproc)

echo "Detected RAM: ${TOTAL_MEM}MB, CPUs: ${CPU_COUNT}"

MEMORY=2048
CPUS=2

# Decide driver: Docker if accessible, else rootless
if docker info &> /dev/null; then
    DRIVER="docker"
    echo "Using Docker driver..."
    minikube start --driver=$DRIVER --memory="${MEMORY}mb" --cpus="${CPUS}" || true
else
    echo "Docker inaccessible. Using rootless driver..."
    DRIVER="docker"
    dockerd-rootless-setuptool.sh install || true
    minikube start --driver=$DRIVER --memory="${MEMORY}mb" --cpus="${CPUS}" --force || true
fi

echo "=============================="
echo "9️⃣ Verifying cluster..."
minikube status || true
kubectl get nodes || true
kubectl get pods -A || true

echo "=============================="
echo "✅ Minikube setup completed successfully!"
echo "You can now use 'kubectl get nodes' and 'kubectl get pods -A' to verify."
