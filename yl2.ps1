# 1. Küsi ees- ja perekonnanimi, keda on vaja kustutada
$firstName = Read-Host -Prompt "Sisesta kustutatava kasutaja eesnimi (ladina tähed)"
$lastName  = Read-Host -Prompt "Sisesta kustutatava kasutaja perekonnanimi (ladina tähed)"

# 2. Moodusta kasutajanimi ees.perenimi (nii nagu eelmises ülesandes)
$firstNameLower = $firstName.ToLower()
$lastNameLower  = $lastName.ToLower()
$username       = "$firstNameLower.$lastNameLower"

Write-Host "Kontrollin, kas kasutaja '$username' eksisteerib..."

# Soovi korral võib süsteemse vea maha suruda ErrorActioniga
$user = Get-LocalUser -Name $username -ErrorAction SilentlyContinue

if (-not $user) {
    # 4. Kasutajat ei ole
    Write-Host "Kasutajat '$username' ei leitud. Midagi ei kustutatud."
}
else {
    Write-Host "Leidsin kasutaja '$username'. Proovin kustutada..."

    # Kustuta kasutaja, vead maha vaikides; kontrollime ise $?-iga
    Remove-LocalUser -Name $username -ErrorAction SilentlyContinue

    if ($?) {
        # 3. Kustutamine õnnestus
        Write-Host "Kasutaja '$username' kustutati edukalt."
    }
    else {
        # 4. Kustutamine ebaõnnestus mingil muul põhjusel
        Write-Host "Kasutaja '$username' kustutamine ebaõnnestus."
        $lastError = $Error[0]
        if ($lastError) {
            Write-Host "Veateade: $($lastError.Exception.Message)"
        }
        else {
            Write-Host "Süsteemne veateade puudub, kontrolli logisid."
        }
    }
}

# Kui tahad kogu skripti ajaks punased vead maha võtta:
# $ErrorActionPreference = 'SilentlyContinue'
# ... käsud ...
# $ErrorActionPreference = 'Continue'
