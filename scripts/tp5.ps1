# A lancer depuis la racine du depot : powershell -ExecutionPolicy Bypass -File .\scripts\tp5.ps1
# TP 5 - mesures avant / apres, SBOM et test de l'image durcie
$ErrorActionPreference = "Continue"
$Root = Split-Path $PSScriptRoot
Set-Location $Root
$R = Join-Path $Root "tp5-resultats"
New-Item -ItemType Directory -Force $R | Out-Null
$v1 = Join-Path (Split-Path $Root) "cantine-v1"
$sock = "/var/run/docker.sock:/var/run/docker.sock"
$trivy = "aquasec/trivy:0.76.2"
$hado = "hadolint/hadolint:v2.15.1"

function Run($file, [scriptblock]$cmd) {
  Write-Host "==> $file"
  & $cmd *>&1 | ForEach-Object { "$_" } | Out-File -Encoding utf8 (Join-Path $R $file)
}

# Image d'origine (premier commit)
if (-not (Test-Path $v1)) { git worktree add ../cantine-v1 (git rev-list --max-parents=0 HEAD) }
Run "01_hadolint_avant.txt" { docker run --rm -v "${v1}:/src" $hado hadolint /src/Dockerfile }
Run "02_build_v1.txt" { docker build -t cantine:v1 $v1 }
Run "03_trivy_v1.txt" { docker run --rm -v $sock -v trivy-cache:/root/.cache $trivy image --severity CRITICAL,HIGH cantine:v1 }
Run "03_trivy_v1_json.txt" { docker run --rm -v $sock -v trivy-cache:/root/.cache -v "${R}:/out" $trivy image --format json --output /out/trivy_v1.json cantine:v1 }
Run "04_history_v1.txt" { docker history --no-trunc cantine:v1 }
Run "04_history_v1_key.txt" { docker history --no-trunc cantine:v1 | Select-String key }

# Image de base epinglee par empreinte
docker pull python:3.12-slim | Out-Null
$rd = docker inspect --format "{{index .RepoDigests 0}}" python:3.12-slim
$base = "python:3.12-slim@" + $rd.Split("@")[1]
(Get-Content Dockerfile) -replace "__PYTHON_SLIM__", $base | Set-Content -Encoding ascii Dockerfile
$base | Out-File -Encoding utf8 (Join-Path $R "00_image_de_base.txt")

# Image durcie
Run "05_hadolint_apres.txt" { docker run --rm -v "$($PWD.Path):/src" $hado hadolint /src/Dockerfile }
Run "06_build_v2.txt" { docker build -t cantine:v2 . }
Run "07_trivy_v2.txt" { docker run --rm -v $sock -v trivy-cache:/root/.cache $trivy image --severity CRITICAL,HIGH cantine:v2 }
Run "07_trivy_v2_json.txt" { docker run --rm -v $sock -v trivy-cache:/root/.cache -v "${R}:/out" $trivy image --format json --output /out/trivy_v2.json cantine:v2 }
Run "08_history_v2.txt" { docker history --no-trunc cantine:v2 }
Run "08_history_v2_key.txt" { docker history --no-trunc cantine:v2 | Select-String key }
Run "09_tailles.txt" { docker images cantine }

# SBOM
Run "10_sbom.txt" { docker run --rm -v $sock -v trivy-cache:/root/.cache -v "${R}:/out" $trivy image --format cyclonedx --output /out/sbom.cdx.json cantine:v2 }

# Test de l'image durcie
docker rm -f cantine-v2-test 2>$null | Out-Null
docker run -d --name cantine-v2-test -p 5001:5000 cantine:v2 | Out-Null
Start-Sleep -Seconds 25
Run "11_test_v2.txt" {
  "health: " + (Invoke-WebRequest -UseBasicParsing http://localhost:5001/health).Content
  "utilisateur: " + (docker exec cantine-v2-test whoami)
  "healthcheck: " + (docker inspect --format "{{.State.Health.Status}}" cantine-v2-test)
}
docker rm -f cantine-v2-test | Out-Null
Write-Host "TERMINE : resultats dans tp5-resultats"
