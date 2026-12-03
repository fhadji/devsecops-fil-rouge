# A lancer depuis la racine du depot : powershell -ExecutionPolicy Bypass -File .\scripts\tp6.ps1
# TP 6 - Pod Security Standards puis Kyverno, sur un cluster kind local
$ErrorActionPreference = "Continue"
$Root = Split-Path $PSScriptRoot
Set-Location $Root
$R = Join-Path $Root "tp6-resultats"
New-Item -ItemType Directory -Force $R | Out-Null

function Run($file, [scriptblock]$cmd) {
  Write-Host "==> $file"
  $o = & $cmd *>&1 | ForEach-Object { "$_" }
  $o | Out-File -Encoding utf8 (Join-Path $R $file)
  $o | Out-Host
}
function Refresh-Path {
  $env:Path = [Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [Environment]::GetEnvironmentVariable("Path","User")
}

# 0. Outils (installes avec winget s'ils manquent)
$pkgs = [ordered]@{ kind = "Kubernetes.kind"; kubectl = "Kubernetes.kubectl"; helm = "Helm.Helm" }
foreach ($t in $pkgs.Keys) {
  if (-not (Get-Command $t -ErrorAction SilentlyContinue)) {
    Write-Host "Installation de $t ..."
    winget install -e --id $pkgs[$t] --accept-source-agreements --accept-package-agreements
    Refresh-Path
  }
}
Run "00_versions.txt" { kind version; kubectl version --client; helm version }

# ---------- Partie 1 : Pod Security Standards ----------
if (-not (kind get clusters 2>$null | Select-String -SimpleMatch "devsecops")) {
  Run "01_cluster.txt" { kind create cluster --name devsecops }
}
kubectl config use-context kind-devsecops | Out-Null
Run "02_namespace.txt" {
  kubectl create namespace cantine
  kubectl label namespace cantine pod-security.kubernetes.io/enforce=restricted --overwrite
  kubectl get namespace cantine --show-labels
}

# Manifeste vulnerable du premier commit, dans le namespace cantine
$first = git rev-list --max-parents=0 HEAD
$vuln = Join-Path $R "deployment-vulnerable.yaml"
(git show "${first}:k8s/deployment.yaml") -replace "namespace: default", "namespace: cantine" | Out-File -Encoding ascii $vuln
Run "03_apply_vulnerable.txt" { kubectl apply -f $vuln }
Start-Sleep -Seconds 15
Run "04_pods_vulnerable.txt" { kubectl get deploy,rs,pods -n cantine }
Run "05_events_vulnerable.txt" { kubectl get events -n cantine --sort-by=.lastTimestamp }
kubectl delete -f $vuln --wait=true | Out-Null

# Image signee par le workflow (TP 5), referencee par son empreinte
$img = "ghcr.io/fhadji/cantine:c4578f74ae141858f6d052442570330eb63d296c"
docker pull $img *>&1 | ForEach-Object { "$_" } | Out-File -Encoding utf8 (Join-Path $R "06_pull_image_signee.txt")
if ($LASTEXITCODE -eq 0) {
  $ref = docker inspect --format "{{index .RepoDigests 0}}" $img
} else {
  Write-Host "Image signee introuvable sur GHCR : repli sur l'image locale cantine:v2 (non signee)"
  kind load docker-image cantine:v2 --name devsecops
  $ref = "docker.io/library/cantine:v2"
}
$ref | Out-File -Encoding ascii (Join-Path $R "06_image_utilisee.txt")
(Get-Content k8s\deployment.yaml) -replace "__IMAGE__", $ref | Set-Content -Encoding ascii k8s\deployment.yaml

Run "07_secret.txt" { kubectl create secret generic cantine-secrets -n cantine --from-literal=PAYMENT_API_KEY=valeur-de-test }
Run "08_apply_corrige.txt" {
  kubectl apply -f k8s\deployment.yaml
  kubectl rollout status deployment/cantine -n cantine --timeout=180s
  kubectl get pods -n cantine -o wide
}

# ---------- Partie 2 : Kyverno refuse les images non signees ----------
Run "09_kyverno_install.txt" {
  helm repo add kyverno https://kyverno.github.io/kyverno/
  helm repo update
  helm install kyverno kyverno/kyverno -n kyverno --create-namespace --version 3.10.0 --wait --timeout 10m
  kubectl get pods -n kyverno
}
Run "10_policy.txt" {
  kubectl apply -f k8s\kyverno\images-signees.yaml
  Start-Sleep -Seconds 15
  kubectl get imagevalidatingpolicies
}

# Copie du manifeste corrige dont seule l'image change : image publique non signee
$ns = Join-Path $R "deployment-non-signee.yaml"
(Get-Content k8s\deployment.yaml) -replace "name: cantine$", "name: cantine-non-signee" -replace "app: cantine$", "app: cantine-non-signee" -replace [regex]::Escape($ref), "docker.io/library/nginx:1.27" | Out-File -Encoding ascii $ns
Run "11_test_non_signee.txt" {
  kubectl apply -f $ns
  Start-Sleep -Seconds 15
  kubectl get deploy,rs,pods -n cantine
  kubectl get events -n cantine --sort-by=.lastTimestamp
}
Run "12_test_signee.txt" {
  kubectl rollout restart deployment/cantine -n cantine
  kubectl rollout status deployment/cantine -n cantine --timeout=180s
  kubectl get pods -n cantine
}
kubectl delete -f $ns --ignore-not-found | Out-Null
Write-Host "TERMINE : resultats dans tp6-resultats"
