## Preparation
```bash
cd ~/sa.it-academy.by/Anatoliy_Radevich/11.Kubernetes.Installation
```

## Task1
> Install *kubectl* for ARM64 and check version
```bash
curl -LO "https://k8s.io(curl -L -s https://k8s.io)/bin/linux/arm64/kubectl"
sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl
rm kubectl
kubectl version --client
```
> Install k9s for ARM64 and check version
> I can select necessary version from *https://github.com/derailed/k9s/releases*
> But I have install-file *~/sa.it-academy.by/k9s_linux_arm64.deb*
```bash
cd ~
sudo apt install ~/k9s_linux_arm64.deb
k9s version
```
> Result
>  ____  __ ________       
> |    |/  /   __   \______
> |       /\____    /  ___/
> |    \   \  /    /\___  \
> |____|\__ \/____//____  /
>          \/           \/ 
> 
> Version:    v0.60.0
> Commit:     04f008ac9822ce10cac1483a45e372ae75a6208d
> Date:       2026-12-06T17:14:25Z

> *kubectl* and *k9s* must see my cluster. Run k9s
```bash
ssh -J jump_sa@178.124.206.53:32511 student@192.168.208.1
sudo cp /etc/kubernetes/admin.conf ~/admin.conf
sudo chown student:student ~/admin.conf
exit
# exit from 178.124.206.53
mkdir -p ~/.kube
scp -J jump_sa@178.124.206.53:32511 student@192.168.208.1:~/admin.conf ~/.kube/config
# exit from student@node1 (192.168.208.1) to my VM
exit

mkdir -p ~/.kube
nano ~/.kube/config
# I see keys
chmod 600 ~/.kube/config
ssh -f -N -J jump_sa@178.124.206.53:32511 -L 6443:192.168.208.1:6443 student@192.168.208.1
kubectl get nodes
# NAME    STATUS   ROLES           AGE     VERSION
# node1   Ready    control-plane   2d18h   v1.36.4
# node2   Ready    <none>          2d18h   v1.36.4

k9s
# I see k9s. I pressed button "0". I see pods
```




> Create file *shell-pod.yaml*
```bash
cd ~/sa.it-academy.by/Anatoliy_Radevich/11.Kubernetes.Installation
cat <<EOF > shell-pod.yaml
apiVersion: v1
kind: Pod
metadata:
  name: debug-shell
  namespace: default
spec:
  containers:
  - name: netshoot
    image: nicolaka/netshoot
    command: ["/bin/bash", "-c", "sleep infinity"]
EOF

kubectl apply -f 11.Kubernetes.Installation/shell-pod.yaml
kubectl get pods -n default

```
> Add workflow file
```bash
cd ~/sa.it-academy.by/Anatoliy_Radevich/11.Kubernetes.Installation
mkdir workflows
cd workflows
cat <<'EOF' > check-pods.yml
name: Check Kubernetes Pods Status

on:
  workflow_dispatch:
  schedule:
    - cron: '0 * * * *'

jobs:
  check-pods:
    runs-on: ubuntu-latest
    steps:
      - name: Setup kubectl
        uses: azure/setup-kubectl@v4

      - name: Configure kubeconfig
        run: |
          mkdir -p ~/.kube
          echo "${{ secrets.KUBE_CONFIG }}" | base64 -d > ~/.kube/config
          chmod 600 ~/.kube/config

      - name: Check pods in all namespaces
        run: |
          kubectl get pods -A
          FAILED_PODS=$(kubectl get pods -A --no-headers | grep -E "CrashLoopBackOff|Error|Failed|ImagePullBackOff|ErrImagePull|Unknown" || true)
          if [ -n "$FAILED_PODS" ]; then
            echo "::error::Found crashed or failed pods!"
            echo "$FAILED_PODS"
            exit 1
          fi
          echo "All pods are running normally."
EOF
```

