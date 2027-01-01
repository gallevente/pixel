# Builds the file for Google Play, signed with your own key. Asks for the password and keeps it nowhere.
# Make the key first, once: docs\project\Store release.md says how.
# Raise version/code in game\export_presets.cfg for every upload, Google takes each number only once.
param([string]$Key = "$HOME\project-pixel-upload.jks")
$root = Split-Path $PSScriptRoot
if (-not (Test-Path $Key)) { Write-Host "No key at $Key"; exit 1 }
$secret = Read-Host "Password of your key" -AsSecureString
$env:GODOT_ANDROID_KEYSTORE_RELEASE_PATH = $Key
$env:GODOT_ANDROID_KEYSTORE_RELEASE_USER = "upload"
$env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD = [Net.NetworkCredential]::new("", $secret).Password
$env:GRADLE_USER_HOME = "$root\tools\android\gradle"
$appdata = $env:APPDATA
$env:APPDATA = "$root\tools\android\appdata" # Godot's settings with the paths of the Android tools
$out = "$root\builds\store\project-pixel.aab"
$log = "$root\builds\store\build.log"
New-Item -ItemType Directory -Force (Split-Path $out) | Out-Null
if (Test-Path $out) { Remove-Item $out } # or an old file would look like a new one
Write-Host "Building, this takes about two minutes"
try {
	& "$root\tools\godot\Godot_v4.8-stable_win64_console.exe" --headless --path "$root\game" --export-release "Google Play" $out *> $log
} finally {
	$env:APPDATA = $appdata
	Remove-Item Env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD
}
if (Test-Path $out) { Write-Host "Done: $out" } else { Write-Host "That didn't work. Is the password right? More in $log"; exit 1 }
