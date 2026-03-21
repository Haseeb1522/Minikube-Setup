#!/bin/bash
# Filename: minikube-setup.sh
# Fully automated Minikube + kubectl setup (No logout required)

set -e

echo "=============================="
echo "1️⃣ Updating system..."
sudo apt update -y

echo "=============================="
echo "2️⃣ Installing dependencies..."
sudo apt install -y curl wget apt-transport-https ca-certificates software-properties-common conntrack

echo "=============================="
echo "3️⃣ Installing Docker..."
if ! command -v docker &> /dev/null; then
    curl -fsSL https://get.docker.com | sudo sh
else
    echo "Docker already installed"
fi

echo "=============================="
echo "4️⃣ Starting Docker..."
sudo systemctl enable docker
sudo systemctl start docker

echo "=============================="
echo "5️⃣ Fixing Docker permissions..."
sudo usermod -aG docker $USER

# Apply group immediately
if ! groups $USER | grep -q docker; then
    echo "Applying docker group without logout..."
    exec sg docker "$0"
fi

echo "Docker group applied successfully"

echo "=============================="
echo "6️⃣ Verifying Docker..."
docker ps

echo "=============================="
echo "7️⃣ Installing Minikube..."
if ! command -v minikube &> /dev/null; then
    curl -LO https://storage.googleapis.com/minikube/releases/latest/minikube-linux-amd64
    sudo install minikube-linux-amd64 /usr/local/bin/minikube
fi
minikube version

echo "=============================="
echo "8️⃣ Installing kubectl..."
if ! command -v kubectl &> /dev/null; then
    curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
    sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl
fi
kubectl version --client

echo "=============================="
echo "9️⃣ Starting Minikube..."

MEMORY=2048
CPUS=2

minikube start --driver=docker --memory=${MEMORY}mb --cpus=${CPUS}

echo "=============================="
echo "🔟 Verifying cluster..."
minikube status
kubectl get nodes
kubectl get pods -A

echo "=============================="
echo "✅ SUCCESS: Minikube is fully ready 🚀"
