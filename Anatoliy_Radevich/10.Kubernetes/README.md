## Preparation
```bash
mkdir ~/sa.it-academy.by/Anatoliy_Radevich/10.Kubernetes
cd ~/sa.it-academy.by/Anatoliy_Radevich/10.Kubernetes
```
## Task0
> How to install kubespray *https://github.com/kubernetes-sigs/kubespray*
> I didn't use this code
```bash
#turn off **Swap**
sudo swapoff -a
sudo sed -i '/ swap / s/^\(.*\)$/#\1/g' /etc/fstab

#turn on IP-forwarding
echo "net.ipv4.ip_forward=1" | sudo tee /etc/sysctl.d/99-kubernetes.conf
sudo sysctl --system

# turn off firewall
sudo ufw disable


#Way 1
#install Python-packages
sudo apt update
sudo apt install -y git python3-venv python3-pip

# clone repo of kubespray and create .venv-surrounding
git clone https://github.com/kubernetes-sigs/kubespray.git
cd kubespray
python3 -m venv venv
source venv/bin/activate

#install dependencies
pip install --upgrade pip
pip install -r requirements.txt
#End of Way1

#Way 2
# Install with using docker
docker run --rm -it --mount type=bind,source="$(pwd)"/inventory/sample,dst=/inventory \
  --mount type=bind,source="${HOME}"/.ssh/id_rsa,dst=/root/.ssh/id_rsa \
  quay.io/kubespray/kubespray:v2.31.0 bash
#End of Way2

#Setiing of inventory
cp -rfp inventory/sample inventory/mycluster
declare -a IPS=(10.10.1.3 10.10.1.4 10.10.1.5)
CONFIG_FILE=inventory/mycluster/hosts.yaml python3 contrib/inventory_builder/inventory.py ${IPS[@]}
ansible-playbook -i inventory/mycluster/hosts.yaml --become --become-user=root cluster.yml

#using docker-container (in way2) allow to use  /inventory/hosts.yaml or /inventory/inventory.ini
```

# Task1
```bash
docker --version
# Docker version 29.10.2, build 57d3ebd
docker info > /dev/null && echo "Docker is running"
# Docker is running
```
> Install *kubectl*
```bash
# There is no way to install with *apt* or *apt-get* on ARM64
sudo snap install kubectl --classic

kubectl version --client
#Client Version: v1.35.12
#Kustomize Version: v5.7.1
```
> Install *kind*
```bash
sudo snap install kind --classic
#repair *Kind*
sudo rm -f /usr/local/bin/kind
hash -r

GH="github.com"
REPO="kubernetes-sigs/kind/releases/download/v0.27.0"
curl -Lo ./kind "https://${GH}/${REPO}/kind-linux-arm64"
chmod +x ./kind && sudo mv ./kind /usr/local/bin/kind
kind version
#kind v0.27.0 go1.23.6 linux/arm64
```

>Create cluster, check pods, nodes and cluster
```bash
kind create cluster --name my-cluster-name
#cluster created (Set kubectl context to "kind-my-cluster-name")

kubectl get nodes
#NAME                            STATUS   ROLES           AGE   VERSION
#my-cluster-name-control-plane   Ready    control-plane   44s   v1.32.2

kubectl get pods -A
#I see table with pods

kubectl cluster-info
#Kubernetes control plane is running at https://127.0.0.1:42419
#CoreDNS is running at https://127.0.0.1:42419/api/v1/namespaces/kube-system/services/kube-dns:dns/proxy
#To further debug and diagnose cluster problems, use 'kubectl cluster-info dump'.
```

## Task2
> Install *Minikube* and check installed version
```bash
GH_HOST="github.com"
GH_PATH="kubernetes/minikube/releases/latest/download"
curl -LO "https://${GH_HOST}/${GH_PATH}/minikube_latest_arm64.deb"
sudo dpkg -i minikube_latest_arm64.deb
rm -f minikube_latest_arm64.deb
minikube version
#minikube version: v1.39.0
```
> Run Minikube and check statuses of nodes, pods, cluster-info
```bash
minikube start --driver=docker --nodes=1
# Done! kubectl is now configured to use "minikube" cluster and "default" namespace by default

minikube status
#minikube
#type: Control Plane
#host: Running
#kubelet: Running
#apiserver: Running
#kubeconfig: Configured

kubectl get nodes -o wide
# NAME       STATUS   ROLES           AGE     VERSION   INTERNAL-IP    EXTERNAL-IP   OS-IMAGE     
# minikube   Ready    control-plane   3m14s   v1.37.0   192.168.49.2   <none>        Debian GNU/Linux 12 (bookworm)

# KERNEL-VERSION              CONTAINER-RUNTIME
# 6.8.0-155-generic (arm64)   containerd://2.3.4

kubectl get pods -A

#NAMESPACE     NAME                               READY   STATUS    RESTARTS   AGE
#kube-system   coredns-559f6c778d-zqtp4           1/1     Running   0          4m48s
#kube-system   etcd-minikube                      1/1     Running   0          4m56s
#kube-system   kindnet-dcl76                      1/1     Running   0          4m48s
#kube-system   kube-apiserver-minikube            1/1     Running   0          4m55s
#kube-system   kube-controller-manager-minikube   1/1     Running   0          4m55s
#kube-system   kube-proxy-tbbpx                   1/1     Running   0          4m48s
#kube-system   kube-scheduler-minikube            1/1     Running   0          4m55s
#kube-system   storage-provisioner                1/1     Running   0          4m54s


kubectl cluster-info
#Kubernetes control plane is running at https://192.168.49.2:8443
#CoreDNS is running at https://192.168.49.2:8443/api/v1/namespaces/kube-system/services/kube-dns:dns/proxy
```

## Task3
> I have yet repository *https://github.com/AnatoliyRadevich1/sa.it-academy.by*
> with using branch *md-sa2-37-26*
> Create workflo-file for *Actions* in GitHub
```bash
mkdir ~/sa.it-academy.by/.github/workflows
cd ~/sa.it-academy.by/.github/workflows
cat << 'EOF' > kind-cluster.yml
name: KinD Cluster Setup

on:
  push:
    branches:
      - md-sa2-37-26
    paths:
      - 'Anatoliy_Radevich/10.Kubernetes/**'
      - '.github/workflows/kind-cluster.yml'

jobs:
  setup-kind:
    name: Create and Verify KinD Cluster
    runs-on: ubuntu-latest

    steps:
      - name: Checkout repository
        uses: actions/checkout@v4

      - name: Create KinD Cluster
        uses: helm/kind-action@v1.12.0
        with:
          cluster_name: ci-cluster
          wait: 60s

      - name: Verify Cluster Status
        run: |
          kubectl cluster-info
          kubectl get nodes -o wide
          kubectl get pods -A
EOF
```
> Push workflow-file to Github
```bash
cd ~/sa.it-academy.by/
git checkout md-sa2-37-26
git add .github/workflows/kind-cluster.yml
git commit -m "HW10: Add GitHub Actions workflow for KinD cluster"
git push origin md-sa2-37-26
```
> Open *https://github.com/AnatoliyRadevich1/sa.it-academy.by/actions*
> I see workflow "HW10: Add GitHub Actions workflow for KinD cluster" with green round

## Task 4
> Create workflow-file for MiniKube-cluster
```bash
cd ~/sa.it-academy.by
mkdir -p .github/workflows

cat << 'EOF' > .github/workflows/minikube-cluster.yml
name: Minikube Cluster Setup

on:
  pull_request:
    branches:
      - md-sa2-37-26
    paths:
      - 'Anatoliy_Radevich/10.Kubernetes/**'
      - '.github/workflows/minikube-cluster.yml'

env:
  MINIKUBE_DRIVER: docker
  MINIKUBE_NODES: 1
  MINIKUBE_CPUS: 2
  MINIKUBE_MEMORY: 2048mb

jobs:
  setup-minikube:
    name: Create and Verify Minikube Cluster
    runs-on: ubuntu-latest

    steps:
      - name: Checkout repository
        uses: actions/checkout@v4

      - name: Start Minikube Cluster and Measure Spin-up Time
        uses: medyagh/setup-minikube@master
        with:
          driver: ${{ env.MINIKUBE_DRIVER }}
          nodes: ${{ env.MINIKUBE_NODES }}
          cpus: ${{ env.MINIKUBE_CPUS }}
          memory: ${{ env.MINIKUBE_MEMORY }}

      - name: Inspect Cluster Metrics (Nodes, K8s Version, Status)
        run: |
          echo "=== Cluster Info ==="
          kubectl cluster-info
          echo "=== Nodes & Kubernetes Version ==="
          kubectl get nodes -o wide
          echo "=== System Pods ==="
          kubectl get pods -A
EOF
```

> As I understood, I need to create my git-branch *test-branch-hw10-task4-minikube*
> to launch workflow after pull request
```bash
cd ~/sa.it-academy.by
git checkout -b test-branch-hw10-task4-minikube
git add .github/workflows/minikube-cluster.yml
git commit -m "HW10: Add GitHub Actions workflow for Minikube"
git push -u origin test-branch-hw10-task4-minikube
```
> Go to *https://github.com/AnatoliyRadevich1/sa.it-academy.by/pulls*
> I see green button *Compare & pull request* and press it
> Opened https://github.com/pluhin/sa.it-academy.by/compare/master...AnatoliyRadevich1:sa.it-academy.by:test-branch-hw10-task4-minikube?expand=1
> base repository: AnatoliyRadevich1/sa.it-academy.by, base: md-sa2-37-26 
> head repository: AnatoliyRadevich1/sa.it-academy.by, compare: test-branch-hw10-task4-minikube
> Press green button *Create pull request*
> Result in https://github.com/AnatoliyRadevich1/sa.it-academy.by/pull/1: Minikube Cluster Setup / Create and Verify Minikube Cluster (pull_request)Successful in 1m
> Press green button *Merge pull request* than *Confirm merge*
> Result: Pull request successfully merged and closed
> Press grey button *Delete branch* to delete branch *test-branch-hw10-task4-minikube*
> Go to *https://github.com/AnatoliyRadevich1/sa.it-academy.by/actions/ ->
> left menu -> *Minikube Cluster Setup* -> click *HW10: Add GitHub Actions workflow for Minikube* -> click *Create and Verify Minikube Cluster*
> how many nodes they have - Inspect Cluster Metrics (Nodes, k8s Version, Status) -> String 21 (1 node **minikube**)
> which latest version of Kubernetes they are using - Inspect Cluster Metrics (Nodes, k8s Version, Status) -> String 21 (version **v1.37.0**)
> how long they spin up (you can provide just timing) - Start Minikube Cluster and Measure Spin-up Time **1m 5s**

> Go to *https://github.com/AnatoliyRadevich1/sa.it-academy.by/actions/ ->
> left menu -> *KinD Cluster Setup* -> click *HW10: Add GitHub Actions workflow for Minikube* -> click *Create and Verify KinD Cluster*
> how many nodes they have - Verify Cluster Status -> String 11 (1 node **ci-cluster-control-plane**)
> which latest version of Kubernetes they are using - Verify Cluster Status -> String 11 (version **v1.32.0**)
> how long they spin up (you can provide just timing) - Create KinD Cluster **51s**

| App name  | Loading time | Quantity of nodes | Version |
|-----------|--------------|-------------------|---------|
| KinD	    | 51s          | 1 node	       | v1.37.0 |
| MiniKube  | 1m5s         | 1 node            | v1.32.0 |

> pull my updates in repo
```bash
cd ~/sa.it-academy.by
git checkout md-sa2-37-26
git pull origin md-sa2-37-26
mkdir -p Anatoliy_Radevich/10.Kubernetes/task4/workflows
cp .github/workflows/minikube-cluster.yml Anatoliy_Radevich/10.Kubernetes/task4/workflows/
```
> git push after updates
```bash
cd ~/sa.it-academy.by
git rm -rf .github/workflows
git add .
git commit -m "HW10: Complete Kubernetes assignments 1-4 and move workflows"
git push origin md-sa2-37-26
```
> Make *Pull Request*
