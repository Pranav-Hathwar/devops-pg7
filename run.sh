(
set -e
if [ "$(basename -- "$0")" = "run.sh" ] && [ -f "$0" ]; then
  cd "$(dirname -- "$0")"
elif [ "$(basename "$PWD")" != "devops-pg7" ]; then
  [ -d devops-pg7 ] || git clone https://github.com/Pranav-Hathwar/devops-pg7.git
  cd devops-pg7
fi
command -v minikube >/dev/null || {
  curl -Lo /tmp/minikube-linux-amd64 https://storage.googleapis.com/minikube/releases/latest/minikube-linux-amd64
  sudo install /tmp/minikube-linux-amd64 /usr/local/bin/minikube
  rm -f /tmp/minikube-linux-amd64
}
minikube version
k() { minikube kubectl -- "$@"; }
minikube status >/dev/null 2>&1 || minikube start --driver=docker
minikube status
k get namespace devops-pg7 >/dev/null 2>&1 || k create namespace devops-pg7
k apply -n devops-pg7 -f nginx-deployment.yaml
k rollout status -n devops-pg7 deployment/nginx-deployment --timeout=300s
k get service -n devops-pg7 nginx-deployment >/dev/null 2>&1 || k expose -n devops-pg7 deployment nginx-deployment --type=NodePort --port=80
k get -n devops-pg7 deployments
k get -n devops-pg7 pods
k get -n devops-pg7 services
url=$(minikube service nginx-deployment -n devops-pg7 --url)
curl -sS --retry 20 --retry-delay 1 --retry-all-errors "$url" 2>/dev/null | grep "<title>"
echo "Program 7 is running at $url"
echo "Remove it with: minikube kubectl -- delete namespace devops-pg7"
)
