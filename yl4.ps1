Import-Module ActiveDirectory

# 1. Küsi ees- ja perekonnanimi
$firstName = Read-Host -Prompt "Sisesta kustutatava AD kasutaja eesnimi"
$lastName  = Read-Host -Prompt "Sisesta kustutatava AD kasutaja perekonnanimi"

# 2. Translit / kasutajanimi ees.perenimi (lihtne näide)
function Convert-ToTranslit {
    param([string]$text)

    $map = @{
        'ä'='a'; 'ö'='o'; 'ü'='u'; 'õ'='o';
        'Ä'='A'; 'Ö'='O'; 'Ü'='U'; 'Õ'='O'
    }

    $result = ""
    foreach ($ch in $text.ToCharArray()) {
        if ($map.ContainsKey($ch)) {
            $result += $map[$ch]
        } else {
            $result += $ch
        }
    }
    return $result
}

$firstNameTrans = Convert-ToTranslit $firstName
$lastNameTrans  = Convert-ToTranslit $lastName

$firstNameLower = $firstNameTrans.ToLower()
$lastNameLower  = $lastNameTrans.ToLower()

$samAccountName = "$firstNameLower.$lastNameLower"

Write-Host "Kontrollin, kas AD kasutaja '$samAccountName' eksisteerib..."

# Kontrolli, kas kasutaja on olemas
$adUser = Get-ADUser -Filter "SamAccountName -eq '$samAccountName'" -ErrorAction SilentlyContinue

if (-not $adUser) {
    # 4. Kasutajat ei ole
    Write-Host "AD kasutajat '$samAccountName' ei leitud. Midagi ei kustutatud."
}
else {
    Write-Host "Leidsin kasutaja '$samAccountName'. Proovin kustutada..."

    # 3. Kustuta kasutaja, vead maha vaikides, kontrollime ise
    Remove-ADUser -Identity $adUser -Confirm:$false -ErrorAction SilentlyContinue

    if ($?) {
        Write-Host "AD kasutaja '$samAccountName' kustutati edukalt."
    }
    else {
        Write-Host "AD kasutaja '$samAccountName' kustutamine ebaõnnestus."
        $lastError = $Error[0]
        if ($lastError) {
            Write-Host "Veateade: $($lastError.Exception.Message)"
        }
        else {
            Write-Host "Süsteemne veateade puudub, kontrolli AD logisid."
        }
    }
}

# Vajadusel saad kogu skripti ajaks vead maha võtta:
# $ErrorActionPreference = 'SilentlyContinue'
# ...
# $ErrorActionPreference = 'Continue'
