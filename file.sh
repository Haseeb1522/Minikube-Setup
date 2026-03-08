#!/bin/bash
# Filename: minikube-setup.sh
# Purpose: Fully automated Minikube + kubectl setup on Ubuntu

set -e

echo "=============================="
echo "1️⃣ Updating system..."
sudo apt update -y
sudo apt upgrade -y

echo "=============================="
echo "2️⃣ Installing required packages..."
sudo apt install -y curl wget apt-transport-https ca-certificates software-properties-common

echo "=============================="
echo "3️⃣ Installing Docker..."
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh

echo "=============================="
echo "4️⃣ Starting and enabling Docker..."
sudo systemctl start docker
sudo systemctl enable docker

echo "=============================="
echo "5️⃣ Adding current user to docker group..."
sudo usermod -aG docker $USER
echo "You may need to logout/login for docker group changes to take effect."

echo "=============================="
echo "6️⃣ Installing Minikube..."
curl -LO https://storage.googleapis.com/minikube/releases/latest/minikube-linux-amd64
sudo install minikube-linux-amd64 /usr/local/bin/minikube
minikube version

echo "=============================="
echo "7️⃣ Installing kubectl..."
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl
kubectl version --client

echo "=============================="
echo "8️⃣ Starting Minikube cluster..."
# Check CPU/RAM resources
TOTAL_MEM=$(free -m | awk '/^Mem:/{print $2}')
CPU_COUNT=$(nproc)

echo "Detected RAM: ${TOTAL_MEM}MB, CPUs: ${CPU_COUNT}"

# Minimum requirements for Docker driver
MEMORY=2048
CPUS=2

if [ "$TOTAL_MEM" -lt 2048 ] || [ "$CPU_COUNT" -lt 2 ]; then
    echo "⚠️ Low resources detected. Starting Minikube with --force (may be unstable)."
    sudo minikube start --driver=docker --force --memory="${TOTAL_MEM}mb" --cpus="${CPU_COUNT}"
else
    minikube start --driver=docker --memory="${MEMORY}mb" --cpus="${CPUS}"
fi

echo "=============================="
echo "9️⃣ Verifying cluster..."
minikube status
kubectl get nodes
kubectl get pods -A || true

echo "=============================="
echo "✅ Minikube setup completed successfully!"
echo "Run 'kubectl get nodes' and 'kubectl get pods -A' to verify."
