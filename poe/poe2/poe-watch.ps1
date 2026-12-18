param(
  [string]$LoginHost = 'sao.login.pathofexile2.com',
  [int]$Port = 21271,
  [int]$IntervalSeconds = 15,
  [switch]$Demo
)

# While the realm is in maintenance, the login server sends exactly these 4 bytes and closes the socket.
$maintenanceSignature = '00-19-00-2E'

function Get-LoginResponse {
  $client = New-Object Net.Sockets.TcpClient
  try {
    if (-not $client.ConnectAsync($LoginHost, $Port).Wait(5000)) { return 'connect-timeout' }
    $stream = $client.GetStream()
    $stream.ReadTimeout = 5000
    $buffer = New-Object byte[] 4096
    $received = [Collections.Generic.List[byte]]::new()
    try {
      while (($read = $stream.Read($buffer, 0, $buffer.Length)) -gt 0) { $received.AddRange([byte[]]$buffer[0..($read - 1)]) }
      $closed = 'closed'
    } catch {
      $closed = 'kept-open'
    }
    if (-not $received.Count) { return "no-data/$closed" }
    return "$([BitConverter]::ToString($received.ToArray()))/$closed"
  } catch {
    return 'connect-error'
  } finally {
    $client.Dispose()
  }
}

function Send-UpNotification([string]$Detail) {
  Write-Host "$(Get-Date -Format 'HH:mm:ss') RESPONSE CHANGED: $Detail - realm is likely up!"
  # WinRT toast APIs are only projected in Windows PowerShell 5.1, not pwsh 7.
  $toast = @"
`$ProgressPreference = 'SilentlyContinue'
[Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime] | Out-Null
[Windows.Data.Xml.Dom.XmlDocument, Windows.Data.Xml.Dom.XmlDocument, ContentType = WindowsRuntime] | Out-Null
`$xml = New-Object Windows.Data.Xml.Dom.XmlDocument
`$xml.LoadXml('<toast scenario="reminder"><visual><binding template="ToastGeneric"><text>Path of Exile 2 is back online</text><text>The $LoginHost login server stopped reporting maintenance.</text></binding></visual><actions><action content="Dismiss" arguments="dismiss" activationType="system"/></actions><audio src="ms-winsoundevent:Notification.Looping.Alarm" loop="true"/></toast>')
`$appId = '{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\WindowsPowerShell\v1.0\powershell.exe'
[Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier(`$appId).Show([Windows.UI.Notifications.ToastNotification]::new(`$xml))
"@
  powershell.exe -NoProfile -EncodedCommand ([Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($toast)))
  1..3 | ForEach-Object { [Console]::Beep(880, 300); Start-Sleep -Milliseconds 150 }
}

if ($Demo) {
  Send-UpNotification 'DEMO'
  return
}

while ($true) {
  $response = Get-LoginResponse
  $time = Get-Date -Format 'HH:mm:ss'
  if ($response -eq "$maintenanceSignature/closed") {
    Write-Host "$time still in maintenance"
    Start-Sleep -Seconds $IntervalSeconds
    continue
  }
  if ($response -like 'connect-*') {
    Write-Host "$time unreachable ($response), retrying"
    Start-Sleep -Seconds $IntervalSeconds
    continue
  }

  Send-UpNotification $response
  break
}
