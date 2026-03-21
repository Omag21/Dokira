Param(
  [ValidateSet("heroku","azure","both")]
  [string]$Target = "both",
  [ValidateSet("test","prod")]
  [string]$Env = "test",
  [string]$HerokuApp = "dokira-test",
  [string]$AzureRg = "dokira-test-rg",
  [string]$AzureLocation = "westeurope",
  [string]$AcrName = "dokiraacr",
  [string]$WebAppName = "dokira-test-app",
  [string]$AppPlanName = "dokira-plan",
  [string]$PgName = "dokira-pg",
  [string]$PgAdminUser = "dokiraadmin",
  [string]$PgAdminPassword = "ChangeMe!12345",
  [string]$PgTier = "Burstable",
  [string]$PgSkuName = "Standard_B1ms",
  [string]$PgPublicAccess = "0.0.0.0-0.0.0.0",
  [string]$SecretKey = "change-me",
  [string]$AdminBootstrapToken = "change-me-token",
  [string]$AdminEmail = "admin@example.com",
  [string]$AdminPassword = "ChangeMe!12345",
  [string]$AdminFirstName = "Test",
  [string]$AdminLastName = "Admin",
  [string]$AdminPhone = "000000000",
  [switch]$TailLogs
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Ensure-Command($name) {
  if (-not (Get-Command $name -ErrorAction SilentlyContinue)) {
    throw "Commande manquante: $name"
  }
}

function Apply-EnvDefaults {
  if ($Env -eq "prod") {
    if (-not $PSBoundParameters.ContainsKey("HerokuApp")) { $script:HerokuApp = "dokira-prod" }
    if (-not $PSBoundParameters.ContainsKey("AzureRg")) { $script:AzureRg = "dokira-prod-rg" }
    if (-not $PSBoundParameters.ContainsKey("AcrName")) { $script:AcrName = "dokiraacrprod" }
    if (-not $PSBoundParameters.ContainsKey("WebAppName")) { $script:WebAppName = "dokira-prod-app" }
    if (-not $PSBoundParameters.ContainsKey("AppPlanName")) { $script:AppPlanName = "dokira-prod-plan" }
    if (-not $PSBoundParameters.ContainsKey("PgName")) { $script:PgName = "dokira-pg-prod" }
  }
}

function Bootstrap-Admin($baseUrl) {
  if (-not $AdminBootstrapToken) { return }
  $uri = "$baseUrl/bootstrap-admin?token=$AdminBootstrapToken"

  Write-Host "== Bootstrap admin"
  for ($i = 0; $i -lt 12; $i++) {
    try {
      Invoke-WebRequest -Method Post -Uri $uri -TimeoutSec 15 | Out-Null
      Write-Host "Admin bootstrap attempted at $uri"
      return
    } catch {
      Start-Sleep -Seconds 5
    }
  }
  Write-Host "Bootstrap admin failed (timeout). Try again later: $uri"
}

function Deploy-Heroku {
  Ensure-Command heroku

  Write-Host "== Heroku container login"
  heroku container:login

  Write-Host "== Create app (if not exists)"
  try {
    heroku apps:info -a $HerokuApp --json | Out-Null
  } catch {
    try {
      $created = heroku create $HerokuApp --json | ConvertFrom-Json
      if ($created.name) { $script:HerokuApp = $created.name }
    } catch {
      $created = heroku create --json | ConvertFrom-Json
      if ($created.name) { $script:HerokuApp = $created.name }
    }
  }

  Write-Host "== Add Postgres (mini)"
  try { heroku addons:create heroku-postgresql:mini -a $HerokuApp } catch {}

  Write-Host "== Set env"
  heroku config:set `
    SECRET_KEY="$SecretKey" `
    ADMIN_BOOTSTRAP_TOKEN="$AdminBootstrapToken" `
    ADMIN_EMAIL="$AdminEmail" `
    ADMIN_PASSWORD="$AdminPassword" `
    ADMIN_FIRST_NAME="$AdminFirstName" `
    ADMIN_LAST_NAME="$AdminLastName" `
    ADMIN_PHONE="$AdminPhone" -a $HerokuApp

  Write-Host "== Build and release container"
  Push-Location backend
  heroku container:push web -a $HerokuApp
  heroku container:release web -a $HerokuApp
  Pop-Location

  if ($TailLogs) {
    Write-Host "== Logs"
    heroku logs --tail -a $HerokuApp
  }

  try {
    $info = heroku apps:info -a $HerokuApp --json | ConvertFrom-Json
    if ($info.web_url) {
      Bootstrap-Admin $info.web_url.TrimEnd("/")
    }
  } catch {}
}

function Deploy-Azure {
  Ensure-Command az
  Ensure-Command docker

  Write-Host "== Azure login"
  az login | Out-Null

  Write-Host "== Resource group"
  $existingRg = $null
  try {
    $existingRg = az group show -n $AzureRg --query location -o tsv
  } catch {}

  if ($existingRg) {
    if ($existingRg -ne $AzureLocation) {
      throw "Le groupe de ressources '$AzureRg' existe en '$existingRg'. Choisis un nouveau nom de RG pour la region '$AzureLocation'."
    }
  } else {
    az group create -n $AzureRg -l $AzureLocation | Out-Null
  }

  Write-Host "== PostgreSQL Flexible Server"
  $pgExists = $false
  try {
    az postgres flexible-server show -g $AzureRg -n $PgName | Out-Null
    $pgExists = $true
  } catch {}
  if (-not $pgExists) {
    az postgres flexible-server create `
      -g $AzureRg `
      -n $PgName `
      -l $AzureLocation `
      --admin-user $PgAdminUser `
      --admin-password $PgAdminPassword `
      --tier $PgTier `
      --sku-name $PgSkuName `
      --storage-size 32 `
      --version 16 `
      --public-access $PgPublicAccess | Out-Null
  }

  Write-Host "== Allow Azure services"
  az postgres flexible-server firewall-rule create `
    -g $AzureRg `
    -n $PgName `
    --rule-name allow-azure `
    --start-ip-address 0.0.0.0 `
    --end-ip-address 0.0.0.0 | Out-Null

  Write-Host "== ACR build (local docker)"
  try {
    az acr show -n $AcrName -g $AzureRg | Out-Null
  } catch {
    az acr create -n $AcrName -g $AzureRg --sku Basic | Out-Null
  }
  az acr update -n $AcrName --admin-enabled true | Out-Null
  az acr login -n $AcrName | Out-Null
  Push-Location backend
  $image = "$AcrName.azurecr.io/dokira:latest"
  docker build -t $image .
  docker push $image
  Pop-Location

  Write-Host "== App Service"
  $planCreated = $false
  for ($i = 0; $i -lt 3; $i++) {
    try {
      az appservice plan create -g $AzureRg -n $AppPlanName --is-linux --sku B1 | Out-Null
      $planCreated = $true
      break
    } catch {
      Start-Sleep -Seconds 20
    }
  }
  if (-not $planCreated) {
    throw "Echec creation App Service Plan '$AppPlanName'. Reessayer ou changer de region."
  }
  az webapp create -g $AzureRg -p $AppPlanName -n $WebAppName `
    --deployment-container-image-name "$AcrName.azurecr.io/dokira:latest" | Out-Null

  Write-Host "== Bind ACR"
  $acrUser = az acr credential show -n $AcrName --query username -o tsv
  $acrPass = az acr credential show -n $AcrName --query passwords[0].value -o tsv
  az webapp config container set -g $AzureRg -n $WebAppName `
    --docker-custom-image-name "$AcrName.azurecr.io/dokira:latest" `
    --docker-registry-server-url "https://$AcrName.azurecr.io" `
    --docker-registry-server-user $acrUser `
    --docker-registry-server-password $acrPass | Out-Null

  Write-Host "== App settings"
  $dbUrl = "postgresql://${PgAdminUser}:${PgAdminPassword}@${PgName}.postgres.database.azure.com:5432/dokira?sslmode=require"
  az webapp config appsettings set -g $AzureRg -n $WebAppName `
    --settings `
    SECRET_KEY="$SecretKey" `
    ADMIN_BOOTSTRAP_TOKEN="$AdminBootstrapToken" `
    ADMIN_EMAIL="$AdminEmail" `
    ADMIN_PASSWORD="$AdminPassword" `
    ADMIN_FIRST_NAME="$AdminFirstName" `
    ADMIN_LAST_NAME="$AdminLastName" `
    ADMIN_PHONE="$AdminPhone" `
    DATABASE_URL="$dbUrl" | Out-Null

  Write-Host "== Restart"
  az webapp restart -g $AzureRg -n $WebAppName | Out-Null

  Write-Host "== URL"
  $url = az webapp show -g $AzureRg -n $WebAppName --query defaultHostName -o tsv
  $fullUrl = "https://$url"
  Write-Host $fullUrl
  Bootstrap-Admin $fullUrl
}

Apply-EnvDefaults

if ($Target -eq "heroku") { Deploy-Heroku; exit }
if ($Target -eq "azure") { Deploy-Azure; exit }

Deploy-Heroku
Deploy-Azure
