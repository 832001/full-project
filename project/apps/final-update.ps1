param(
    [string]$InstallMode = "Now",
    [string]$RebootMode = "Now",
    [string]$RebootRange = "01:00-04:00"
)

$LogPath = "C:\Temp\wsus_update_log.txt"
Start-Transcript -Path $LogPath -Append

Write-Output "Starting WSUS update at $(Get-Date)"
$Session = New-Object -ComObject Microsoft.Update.Session
$Searcher = $Session.CreateUpdateSearcher()
$SearchResult = $Searcher.Search("IsInstalled=0 and Type='Software'")

if ($SearchResult.Updates.Count -eq 0) {
    Write-Output "No updates available."
    Stop-Transcript
    exit 0
}

$UpdatesToDownload = New-Object -ComObject Microsoft.Update.UpdateColl
foreach ($Update in $SearchResult.Updates) {
    $UpdatesToDownload.Add($Update) | Out-Null
}

$Downloader = $Session.CreateUpdateDownloader()
$Downloader.Updates = $UpdatesToDownload
$Downloader.Download()

$UpdatesToInstall = New-Object -ComObject Microsoft.Update.UpdateColl
foreach ($Update in $SearchResult.Updates) {
    if ($Update.IsDownloaded) {
        $UpdatesToInstall.Add($Update) | Out-Null
    }
}

$Installer = $Session.CreateUpdateInstaller()
$Installer.Updates = $UpdatesToInstall
$Result = $Installer.Install()

Write-Output "Install result: $($Result.ResultCode)"
Write-Output "Reboot required: $($Result.RebootRequired)"

if ($Result.RebootRequired) {
    if ($RebootMode -eq "Now") {
        Write-Output "Rebooting now..."
        Restart-Computer -Force
    } elseif ($RebootMode -eq "Random") {
        $startHour = [int]$RebootRange.Split("-")[0].Split(":")[0]
        $endHour = [int]$RebootRange.Split("-")[1].Split(":")[0]
        $randomHour = Get-Random -Minimum $startHour -Maximum ($endHour + 1)
        $randomMinute = Get-Random -InputObject @(0, 15, 30, 45)
        $scheduledTime = (Get-Date).Date.AddHours($randomHour).AddMinutes($randomMinute)
        Write-Output "Scheduling reboot at $scheduledTime"
        schtasks /Create /SC ONCE /TN "ScheduledReboot" /TR "shutdown /r /t 0" /ST $scheduledTime.ToString("HH:mm") /RL HIGHEST /F
    }
}

Stop-Transcript
