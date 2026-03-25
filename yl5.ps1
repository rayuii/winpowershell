Import-Module ActiveDirectory

# Woshub stiilis juhusliku parooli generaator
function New-RandomPassword {
    param(
        [int]$Length = 12,
        [int]$NonAlphaChars = 3
    )

    Add-Type -AssemblyName 'System.Web'
    return [System.Web.Security.Membership]::GeneratePassword($Length, $NonAlphaChars)
}

# Ühe kasutaja loomine (saad panna hiljem CSV-tsüklisse)
$firstName = Read-Host "Sisesta uue kasutaja eesnimi"
$lastName  = Read-Host "Sisesta uue kasutaja perekonnanimi"

$firstNameLower = $firstName.ToLower()
$lastNameLower  = $lastName.ToLower()
$samAccountName = "$firstNameLower.$lastNameLower"

Write-Host "Kontrollin, kas AD kasutaja '$samAccountName' juba eksisteerib..."

$adUser = Get-ADUser -Filter "SamAccountName -eq '$samAccountName'" -ErrorAction SilentlyContinue

if ($adUser) {
    Write-Host "Kasutaja '$samAccountName' on juba olemas AD-s, uut kontot ei looda."
}
else {
    # Woshub generaatoriga juhuslik parool
    $plainPassword = New-RandomPassword -Length 12 -NonAlphaChars 3
    $securePass    = ConvertTo-SecureString $plainPassword -AsPlainText -Force

    Write-Host "Loon uue AD kasutaja '$samAccountName' juhusliku parooliga..."

    New-ADUser `
        -SamAccountName $samAccountName `
        -GivenName $firstName `
        -Surname $lastName `
        -Name "$firstName $lastName" `
        -AccountPassword $securePass `
        -Enabled $true `
        -Path "OU=Users,DC=example,DC=local" `
        -ErrorAction SilentlyContinue

    if ($?) {
        Write-Host "AD kasutaja '$samAccountName' loodi edukalt."

        # Salvesta kasutajanimi + parool faili kasutajanimi.csv
        $out = [PSCustomObject]@{
            Kasutajanimi = $samAccountName
            Parool       = $plainPassword
        }

        $csvPath = "kasutajanimi.csv"

        if (Test-Path $csvPath) {
            $out | Export-Csv -Path $csvPath -Append -NoTypeInformation
        }
        else {
            $out | Export-Csv -Path $csvPath -NoTypeInformation
        }

        Write-Host "Kasutaja ja tema parool salvestati faili $csvPath."
    }
    else {
        Write-Host "AD kasutaja '$samAccountName' loomine ebaõnnestus."
        $lastError = $Error[0]
        if ($lastError) {
            Write-Host "Veateade: $($lastError.Exception.Message)"
        }
    }
}
