# Kasutajate kodukataloogi varunduse skript
# Varundab kõikide kohalike kasutajate kodukataloogid C:\Backup kausta
# Failinimi: kasutajanimi-PP.MM.YYYY.zip

$BackupDir = "C:\Backup"
$Date = Get-Date -Format "dd.MM.yyyy"

# Loo varunduse kaust kui seda pole
if (-not (Test-Path -Path $BackupDir)) {
    New-Item -ItemType Directory -Path $BackupDir | Out-Null
    Write-Host "Loodud varunduse kaust: $BackupDir"
}

# Hangi kõik kohalikud kasutajad (välja arvatud süsteemikontod)
$ExcludedUsers = @("Administrator", "DefaultAccount", "Guest", "WDAGUtilityAccount")
$Users = Get-LocalUser | Where-Object { $_.Enabled -eq $true -and $_.Name -notin $ExcludedUsers }

if ($Users.Count -eq 0) {
    Write-Host "Ühtegi sobivat kasutajat ei leitud."
    exit
}

foreach ($User in $Users) {
    $Username = $User.Name
    $HomeDir = "C:\Users\$Username"

    if (Test-Path -Path $HomeDir) {
        $ZipName = "$Username-$Date.zip"
        $ZipPath = Join-Path -Path $BackupDir -ChildPath $ZipName

        Write-Host "Varundamine: $Username ($HomeDir) -> $ZipPath"

        try {
            if (Test-Path -Path $ZipPath) {
                Remove-Item -Path $ZipPath -Force
            }
            Compress-Archive -Path "$HomeDir\*" -DestinationPath $ZipPath -Force
            Write-Host "  Varundus edukalt loodud: $ZipPath" -ForegroundColor Green
        } catch {
            Write-Host "  VIGA varundamisel kasutajal $Username $_" -ForegroundColor Red
        }
    } else {
        Write-Host "Kasutaja $Username kodukataloog puudub: $HomeDir" -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "=== Varundus lõpetatud ===" -ForegroundColor Green
Write-Host "Kõik varundused asuvad kaustas: $BackupDir"


# =============================================================================
# TAASTAMISE FUNKTSIOON
# =============================================================================

function Restore-UserBackup {
    param (
        [Parameter(Mandatory=$true)]
        [string]$Username,
        [string]$RestoreBackupDir = "C:\Backup",
        [string]$Date = (Get-Date -Format "dd.MM.yyyy")
    )

    $ZipName = "$Username-$Date.zip"
    $ZipPath = Join-Path -Path $RestoreBackupDir -ChildPath $ZipName
    $HomeDir = "C:\Users\$Username"

    if (-not (Test-Path -Path $ZipPath)) {
        Write-Host "VIGA: Varundust ei leitud: $ZipPath" -ForegroundColor Red
        return
    }

    if (Test-Path -Path $HomeDir) {
        Write-Host "Kustutan olemasoleva kodukataloogi sisu: $HomeDir"
        Remove-Item -Path "$HomeDir\*" -Recurse -Force
    } else {
        New-Item -ItemType Directory -Path $HomeDir | Out-Null
    }

    Write-Host "Pakime lahti $ZipPath -> $HomeDir"
    try {
        Expand-Archive -Path $ZipPath -DestinationPath $HomeDir -Force
        Write-Host "Taastamine edukas! Kasutaja $Username kodukataloog taastatud." -ForegroundColor Green
    } catch {
        Write-Host "VIGA taastamisel: $_" -ForegroundColor Red
    }
}

# Näide taastamiseks (kommenta sisse ja muuda kasutajanimi):
# Restore-UserBackup -Username "kasutajanimi"
