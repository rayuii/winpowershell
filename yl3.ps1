Import-Module ActiveDirectory

# Eeldame, et need on juba olemas (nt CSV-st):
$firstNameLower = $firstName.ToLower()
$lastNameLower  = $lastName.ToLower()
$samAccountName = "$firstNameLower.$lastNameLower"

Write-Host "Kontrollin, kas AD kasutaja '$samAccountName' juba eksisteerib..."

# Kontrolli, kas kasutaja on AD-s olemas
$adUser = Get-ADUser -Filter "SamAccountName -eq '$samAccountName'" -ErrorAction SilentlyContinue

if ($adUser) {
    # Kasutaja juba eksisteerib – viisakas teade, EI ürita luua
    Write-Host "Kasutaja '$samAccountName' on juba olemas AD-s, uut kontot ei looda."
}
else {
    Write-Host "Kasutajat '$samAccountName' ei leitud, loon uue kasutaja..."

    # Näidis OU ja muud väljad – kohanda oma keskkonna järgi
    New-ADUser `
        -SamAccountName $samAccountName `
        -GivenName $firstNameLower `
        -Surname $lastNameLower `
        -Name "$firstNameLower $lastNameLower" `
        -AccountPassword (ConvertTo-SecureString "Parool1!" -AsPlainText -Force) `
        -Enabled $true `
        -Path "OU=Users,DC=example,DC=local" `
        -ErrorAction SilentlyContinue

    # Kontrolli viimase käsu õnnestumist ($?)
    if ($?) {
        Write-Host "AD kasutaja '$samAccountName' loodi edukalt."
    }
    else {
        Write-Host "AD kasutaja '$samAccountName' loomine ebaõnnestus."
        $lastError = $Error[0]
        if ($lastError) {
            Write-Host "Veateade: $($lastError.Exception.Message)"
        }
        else {
            Write-Host "Süsteemne veateade puudub, kontrolli AD logisid."
        }
    }
}
