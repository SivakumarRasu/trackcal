$ErrorActionPreference = 'Stop'
if ($env:FIREBASE_AUTH_EMULATOR_HOST -ne '127.0.0.1:9099') { throw 'Start this test with the configured local Auth emulator.' }
$endpoint = 'http://127.0.0.1:9099'
$authBase = "$endpoint/identitytoolkit.googleapis.com/v1/accounts"
function Invoke-Auth([string]$operation, [hashtable]$fields) {
  Invoke-RestMethod -Method Post -Uri ("${authBase}:$operation" + '?key=emulator') -ContentType 'application/json' -Body ($fields | ConvertTo-Json -Compress)
}
$email = 'journal-' + [guid]::NewGuid() + '@example.test'
$secret = [guid]::NewGuid().ToString()
$account = Invoke-Auth signUp @{email=$email; password=$secret; returnSecureToken=$true}
$login = Invoke-Auth signInWithPassword @{email=$email; password=$secret; returnSecureToken=$true}
if ($account.localId -ne $login.localId) { throw 'Identity changed during login' }
$codesUri = "$endpoint/emulator/v1/projects/demo-nutritrack/oobCodes"
Invoke-Auth sendOobCode @{requestType='VERIFY_EMAIL'; idToken=$login.idToken} | Out-Null
$verification = (Invoke-RestMethod $codesUri).oobCodes | Where-Object { $_.email -eq $email -and $_.requestType -eq 'VERIFY_EMAIL' } | Select-Object -Last 1
Invoke-Auth update @{oobCode=$verification.oobCode} | Out-Null
$lookup = Invoke-Auth lookup @{idToken=$login.idToken}
if (!$lookup.users[0].emailVerified) { throw 'Email verification failed' }
Invoke-Auth sendOobCode @{requestType='PASSWORD_RESET'; email=$email} | Out-Null
$reset = (Invoke-RestMethod $codesUri).oobCodes | Where-Object { $_.email -eq $email -and $_.requestType -eq 'PASSWORD_RESET' } | Select-Object -Last 1
$newSecret = [guid]::NewGuid().ToString()
Invoke-Auth resetPassword @{oobCode=$reset.oobCode; newPassword=$newSecret} | Out-Null
$fresh = Invoke-Auth signInWithPassword @{email=$email; password=$newSecret; returnSecureToken=$true}
Invoke-Auth delete @{idToken=$fresh.idToken} | Out-Null
try {
  Invoke-Auth signInWithPassword @{email=$email; password=$newSecret; returnSecureToken=$true} | Out-Null
  throw 'Deleted account could still sign in'
} catch [System.Net.WebException] {
  if ([int]$_.Exception.Response.StatusCode -ne 400) { throw }
}
Write-Output 'Auth emulator passed registration, login, verification, reset, and account deletion.'
