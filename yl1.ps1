# 1. Küsi kasutajalt ees- ja perekonnanimi
$firstName = Read-Host -Prompt "Sisesta eesnimi (ladina tähed)"
$lastName  = Read-Host -Prompt "Sisesta perekonnanimi (ladina tähed)"

# 2. Moodusta kasutajanimi ees.perenimi formaadis (väikeste tähtedega)
$firstNameLower = $firstName.ToLower()
$lastNameLower  = $lastName.ToLower()
$username       = "$firstNameLower.$lastNameLower"

$fullName    = "$firstName $lastName"
$description = "Kohalik kasutaja: $fullName"

# 3. Parool (Parool1!)
$passwordPlain  = "Parool1!"
$passwordSecure = ConvertTo-SecureString $passwordPlain -AsPlainText -Force

Write-Host "Kontrollin, kas kasutaja '$username' juba eksisteerib..."

# 4. Kontrolli, kas kasutaja on juba olemas
$existingUser = Get-LocalUser -Name $username -ErrorAction SilentlyContinue

if ($existingUser) {
    # Kasutaja on juba olemas
    Write-Host "Kasutaja '$username' on juba olemas süsteemis."
}
else {
    # Kasutajat ei ole, proovime luua
    Write-Host "Loon kasutaja '$username' (täisnimi: $fullName)..."

    # Loome kasutaja, vead ei peida (ErrorAction Continue)
    New-LocalUser -Name $username `
                  -FullName $fullName `
                  -Description $description `
                  -Password $passwordSecure `
                  -ErrorAction SilentlyContinue

    # Kontrolli, kas käsk õnnestus
    if ($?) {
        Write-Host "Kasutaja '$username' loodi edukalt."
    }
    else {
        Write-Host "Kasutaja loomine ebaõnnestus."
        # Kuvame viimase vea
        $lastError = $Error[0]
        if ($lastError) {
            Write-Host "Veateade: $($lastError.Exception.Message)"
        }
        else {
            Write-Host "Süsteemne veateade puudub, kontrolli logisid."
        }
    }
}
