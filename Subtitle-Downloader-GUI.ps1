#requires -Version 5.1
<#
.SYNOPSIS
A Windows desktop interface for Get-Subtitles.ps1. No extra GUI framework to install.
#>
[CmdletBinding()]
param([switch]$SmokeTest)
$ErrorActionPreference = 'Stop'

if ([Threading.Thread]::CurrentThread.ApartmentState -ne 'STA') {
    throw 'Open Start-GUI.cmd to run the GUI in STA mode.'
}
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase, System.Windows.Forms
$backend = Join-Path $PSScriptRoot 'Get-Subtitles.ps1'
if (-not (Test-Path -LiteralPath $backend -PathType Leaf)) { throw 'Get-Subtitles.ps1 must be in the same folder.' }
$worker = Join-Path $PSScriptRoot 'Invoke-SubtitleTask.ps1'
if (-not (Test-Path -LiteralPath $worker -PathType Leaf)) { throw 'Invoke-SubtitleTask.ps1 must be in the same folder.' }

[xml]$layout = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="YT Subtitle Downloader" Width="1010" Height="760" MinWidth="760" MinHeight="540"
        WindowStartupLocation="CenterScreen" Background="#F2F5F9" FontFamily="Segoe UI" FontSize="14"
        Foreground="#192A40" UseLayoutRounding="True">
  <Window.Resources>
    <Style TargetType="TextBox">
      <Setter Property="Padding" Value="10,8"/>
      <Setter Property="BorderBrush" Value="#CCD6E3"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="VerticalContentAlignment" Value="Center"/>
      <Setter Property="Foreground" Value="#192A40"/>
    </Style>
    <Style TargetType="Button">
      <Setter Property="Padding" Value="13,9"/>
      <Setter Property="Background" Value="#E7EDF5"/>
      <Setter Property="Foreground" Value="#203952"/>
      <Setter Property="BorderBrush" Value="#D5DEEA"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="FontWeight" Value="SemiBold"/>
      <Setter Property="Cursor" Value="Hand"/>
    </Style>
    <Style x:Key="Primary" TargetType="Button" BasedOn="{StaticResource {x:Type Button}}">
      <Setter Property="Background" Value="#166079"/>
      <Setter Property="Foreground" Value="White"/>
      <Setter Property="BorderBrush" Value="#166079"/>
    </Style>
    <Style TargetType="RadioButton">
      <Setter Property="Margin" Value="0,0,16,9"/>
      <Setter Property="VerticalContentAlignment" Value="Center"/>
    </Style>
    <Style TargetType="CheckBox">
      <Setter Property="VerticalContentAlignment" Value="Center"/>
    </Style>
  </Window.Resources>
  <Grid>
    <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
    <Border Background="#172D43" Padding="26,19">
      <Grid>
        <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
        <StackPanel>
          <TextBlock Text="YT Subtitle Downloader" FontSize="26" FontWeight="Bold" Foreground="White"/>
          <TextBlock Text="Save available captions. No video or audio downloads." Foreground="#C1D2E4" FontSize="14" Margin="0,4,0,0"/>
        </StackPanel>
        <Border Grid.Column="1" CornerRadius="4" Background="#29445F" Padding="10,6" VerticalAlignment="Center">
          <TextBlock Text="v0.3.1" Foreground="#D5E5F3" FontWeight="SemiBold"/>
        </Border>
      </Grid>
    </Border>
    <ScrollViewer Grid.Row="1" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled">
      <StackPanel Margin="24,18,24,18">
        <Border Background="White" CornerRadius="9" BorderBrush="#DCE4ED" BorderThickness="1" Padding="20">
          <StackPanel>
            <TextBlock Text="YouTube link" FontWeight="SemiBold" FontSize="16"/>
            <Grid Margin="0,9,0,4">
              <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
              <TextBox x:Name="UrlBox" AutomationProperties.Name="YouTube link" ToolTip="Paste a full HTTPS video, playlist or channel URL"/>
              <Button x:Name="PasteButton" Grid.Column="1" Content="Paste link" Margin="8,0,0,0"/>
            </Grid>
            <TextBlock Text="Choose single video to avoid an unexpected batch." Foreground="#5A7086" FontSize="12" Margin="0,0,0,11"/>
            <WrapPanel>
              <RadioButton x:Name="SingleMode" Content="Single video / first item" GroupName="Scope" IsChecked="True"/>
              <RadioButton x:Name="BatchMode" Content="Entire playlist or channel" GroupName="Scope"/>
            </WrapPanel>
            <Border Height="1" Background="#E3EAF2" Margin="0,4,0,15"/>
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="22"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
              <StackPanel>
                <TextBlock Text="Subtitle languages" FontWeight="SemiBold" FontSize="16"/>
                <WrapPanel Margin="0,9,0,8">
                  <Button x:Name="BothButton" Content="Hindi + English" Padding="10,5" Margin="0,0,6,5"/>
                  <Button x:Name="HindiButton" Content="Hindi" Padding="10,5" Margin="0,0,6,5"/>
                  <Button x:Name="EnglishButton" Content="English" Padding="10,5" Margin="0,0,0,5"/>
                </WrapPanel>
                <TextBox x:Name="LanguagesBox" Text="hi,en" AutomationProperties.Name="Subtitle language codes" ToolTip="Comma-separated codes or all"/>
                <TextBlock Text="Use codes such as hi, en-US, fr, or all." FontSize="12" Foreground="#5A7086" Margin="0,5,0,0" TextWrapping="Wrap"/>
                <CheckBox x:Name="ManualBox" Content="Creator-provided captions only" Margin="0,13,0,0" ToolTip="Exclude automatic captions and translations"/>
              </StackPanel>
              <StackPanel Grid.Column="2">
                <TextBlock Text="File format" FontWeight="SemiBold" FontSize="16"/>
                <RadioButton x:Name="SrtFormat" GroupName="Format" Content="SRT (SubRip)" IsChecked="True" Margin="0,14,0,8"/>
                <TextBlock Text="For players, editors and timestamped notes. Requires FFmpeg." FontSize="12" Foreground="#5A7086" TextWrapping="Wrap" Margin="20,0,0,11"/>
                <RadioButton x:Name="VttFormat" GroupName="Format" Content="VTT preferred" Margin="0,0,0,8"/>
                <TextBlock Text="Web captions; falls back to available native formats." FontSize="12" Foreground="#5A7086" TextWrapping="Wrap" Margin="20,0,0,0"/>
              </StackPanel>
            </Grid>
          </StackPanel>
        </Border>
        <Border Background="White" CornerRadius="9" BorderBrush="#DCE4ED" BorderThickness="1" Padding="20" Margin="0,12,0,0">
          <StackPanel>
            <TextBlock Text="Save to" FontWeight="SemiBold" FontSize="16"/>
            <Grid Margin="0,9,0,0">
              <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
              <TextBox x:Name="FolderBox" AutomationProperties.Name="Output folder" ToolTip="Folder where captions will be saved"/>
              <Button Grid.Column="1" x:Name="BrowseButton" Content="Browse" Margin="8,0,0,0"/>
              <Button Grid.Column="2" x:Name="OpenFolderButton" Content="Open folder" Margin="8,0,0,0"/>
            </Grid>
            <WrapPanel Margin="0,13,0,0">
              <Button x:Name="DownloadButton" Style="{StaticResource Primary}" Content="Download subtitles" Padding="21,10" Margin="0,0,8,5"/>
              <Button x:Name="ListButton" Content="Check languages" Margin="0,0,8,5" ToolTip="List available subtitle tracks for the first video"/>
              <Button x:Name="StopButton" Content="Stop" IsEnabled="False" Margin="0,0,0,5"/>
            </WrapPanel>
          </StackPanel>
        </Border>
        <Border Background="White" CornerRadius="9" BorderBrush="#DCE4ED" BorderThickness="1" Padding="20" Margin="0,12,0,0">
          <StackPanel>
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
              <TextBlock Text="Activity" FontWeight="SemiBold" FontSize="16" VerticalAlignment="Center"/>
              <WrapPanel Grid.Column="1">
                <Button x:Name="CopyButton" Content="Copy log" Padding="10,5" Margin="0,0,6,0"/>
                <Button x:Name="ClearButton" Content="Clear" Padding="10,5"/>
              </WrapPanel>
            </Grid>
            <ProgressBar x:Name="ProgressBar" Height="4" Minimum="0" Maximum="100" Value="0" Foreground="#166079" Background="#E3EAF2" Margin="0,12,0,7"/>
            <TextBlock x:Name="StatusText" Text="Ready" FontWeight="SemiBold" Foreground="#166079" TextWrapping="Wrap" Margin="0,0,0,9"/>
            <TextBox x:Name="LogBox" AutomationProperties.Name="Activity log" Height="150" IsReadOnly="True" AcceptsReturn="True"
                     VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Auto" TextWrapping="NoWrap"
                     FontFamily="Consolas" FontSize="12" Foreground="#D9E5F2" Background="#1E3247"
                     BorderThickness="0" Padding="12" VerticalContentAlignment="Top"/>
          </StackPanel>
        </Border>
        <Border Background="#E6EFF5" CornerRadius="7" Padding="14" Margin="0,12,0,0">
          <StackPanel>
            <TextBlock x:Name="ToolsStatus" TextWrapping="Wrap" FontSize="13"/>
            <WrapPanel Margin="0,9,0,0">
              <Button x:Name="RefreshButton" Content="Refresh tools" Padding="10,5" Margin="0,0,6,5"/>
              <Button x:Name="TestButton" Content="Offline self-test" Padding="10,5" Margin="0,0,6,5"/>
              <Button x:Name="HelpButton" Content="Setup / help" Padding="10,5" Margin="0,0,0,5"/>
            </WrapPanel>
          </StackPanel>
        </Border>
      </StackPanel>
    </ScrollViewer>
    <Border Grid.Row="2" Background="#E2EAF3" Padding="24,9">
      <TextBlock Text="Only download captions you have permission to save. Caption availability depends on YouTube." Foreground="#4C6278" FontSize="12" TextWrapping="Wrap"/>
    </Border>
  </Grid>
</Window>
'@

$reader = New-Object System.Xml.XmlNodeReader $layout
$window = [Windows.Markup.XamlReader]::Load($reader)
$reader.Close()
$window.MaxHeight = [Windows.SystemParameters]::WorkArea.Height
$controls = @{}
foreach ($name in @(
    'UrlBox','PasteButton','SingleMode','BatchMode','BothButton','HindiButton','EnglishButton','LanguagesBox',
    'ManualBox','SrtFormat','VttFormat','FolderBox','BrowseButton','OpenFolderButton','DownloadButton',
    'ListButton','StopButton','ProgressBar','StatusText','LogBox','CopyButton','ClearButton',
    'ToolsStatus','RefreshButton','TestButton','HelpButton'
)) {
    $controls[$name] = $window.FindName($name)
    if (-not $controls[$name]) { throw "Missing interface control: $name" }
}
$controls.FolderBox.Text = Join-Path $HOME 'YT-Subtitles'
$script:job = $null
$script:stopping = $false

function Show-Notice([string]$message) {
    $null = [Windows.MessageBox]::Show($window, $message, 'YT Subtitle Downloader', 'OK', 'Information')
}

function Write-Activity([string]$message) {
    if ($message) {
        $controls.LogBox.AppendText($message)
        $controls.LogBox.ScrollToEnd()
    }
}

function Refresh-Tools {
    $parts = foreach ($tool in @('yt-dlp','ffmpeg','deno')) {
        if (Get-Command -Name $tool -CommandType Application -ErrorAction SilentlyContinue) {
            "$tool found"
        } else { "$tool missing" }
    }
    $controls.ToolsStatus.Text = 'Local tools: ' + ($parts -join '  |  ') + '. Restart this app after installing tools.'
}
function Set-Busy([bool]$busy) {
    foreach ($name in @('UrlBox','PasteButton','SingleMode','BatchMode','BothButton','HindiButton','EnglishButton',
        'LanguagesBox','ManualBox','SrtFormat','VttFormat','FolderBox','BrowseButton','DownloadButton',
        'ListButton','TestButton','RefreshButton','ClearButton')) {
        $controls[$name].IsEnabled = -not $busy
    }
    $controls.StopButton.IsEnabled = $busy
    $controls.ProgressBar.IsIndeterminate = $busy
    if ($busy) { $controls.ProgressBar.Value = 0 }
}

# Write only data to the task file. The worker uses a fixed local backend script.
function Write-TaskFile([string]$path, [hashtable]$parameters) {
    $json = $parameters | ConvertTo-Json -Depth 5 -Compress
    [IO.File]::WriteAllText($path, $json, [Text.UTF8Encoding]::new($false))
}

# Prefer the worker's explicit status file over Windows PowerShell's sometimes
# unavailable Process.ExitCode. Never equate a missing status with success.
function Get-TaskExitCode([hashtable]$task) {
    if (Test-Path -LiteralPath $task.result -PathType Leaf) {
        try {
            $raw = [IO.File]::ReadAllText($task.result).Trim()
            $parsed = 0
            if ([int]::TryParse($raw, [ref]$parsed)) { return $parsed }
        } catch { }
    }
    try {
        $exitCode = $task.process.ExitCode
        if ($null -ne $exitCode) { return [int]$exitCode }
    } catch { }
    return $null
}

function Read-JobOutput {
    if (-not $script:job) { return }
    foreach ($streamName in @('stdout','stderr')) {
        $stream = $script:job[$streamName + 'Reader']
        $path = $script:job[$streamName]
        if (-not $stream -and (Test-Path -LiteralPath $path -PathType Leaf)) {
            try {
                $file = [IO.File]::Open($path, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::ReadWrite)
                $stream = [IO.StreamReader]::new($file, [Text.Encoding]::UTF8, $true)
                $script:job[$streamName + 'Reader'] = $stream
            } catch { continue }
        }
        if ($stream) {
            try { Write-Activity ($stream.ReadToEnd()) } catch { }
        }
    }
}
function Close-JobFiles {
    if (-not $script:job) { return }
    foreach ($key in @('stdoutReader','stderrReader')) {
        if ($script:job[$key]) { $script:job[$key].Dispose() }
    }
    Remove-Item -LiteralPath $script:job.folder -Recurse -Force -ErrorAction SilentlyContinue
    $script:job.process.Dispose()
    $script:job = $null
}
function Stop-CurrentJob {
    if (-not $script:job -or $script:job.process.HasExited) { return }
    $script:stopping = $true
    $controls.StopButton.IsEnabled = $false
    $controls.StatusText.Text = 'Stopping...'
    # End the worker and its yt-dlp/FFmpeg descendants.
    try {
        $null = & (Join-Path $env:SystemRoot 'System32\taskkill.exe') /PID $script:job.process.Id /T /F 2>&1
    } catch {
        Write-Activity "`r`nStop request failed: $($_.Exception.Message)`r`n"
    }
    if (-not $script:job.process.HasExited) {
        $script:stopping = $false
        $controls.StopButton.IsEnabled = $true
        $controls.StatusText.Text = 'Stop did not complete. Try again.'
    }
}

function Start-Task([ValidateSet('Download','List','Test')][string]$mode) {
    if ($script:job) { return }
    try {
        if (-not (Get-Command -Name 'yt-dlp' -CommandType Application -ErrorAction SilentlyContinue)) {
            throw 'yt-dlp is missing. Open Setup / help, install it, and restart the app.'
        }
        if (($mode -eq 'Test' -or ($mode -eq 'Download' -and $controls.SrtFormat.IsChecked)) -and
            -not (Get-Command -Name 'ffmpeg' -CommandType Application -ErrorAction SilentlyContinue)) {
            throw 'FFmpeg is needed for SRT and the offline self-test. Install it or choose VTT preferred.'
        }
        $parameters = @{}
        if ($mode -eq 'Test') {
            $parameters.SelfTest = $true
        } else {
            $url = $controls.UrlBox.Text.Trim()
            $parsed = $null
            if (-not [Uri]::TryCreate($url, [UriKind]::Absolute, [ref]$parsed) -or
                $parsed.Scheme -ne 'https' -or $parsed.UserInfo -or -not $parsed.IsDefaultPort -or
                $parsed.Host -notmatch '^(?:(?:www\.|m\.|music\.)?youtube\.com|youtu\.be)$' -or
                $parsed.AbsolutePath -eq '/' -or $url -match '[\s"\\]') {
                throw 'Paste a full HTTPS YouTube video, playlist or channel link.'
            }
            $parameters.Url = $url
            if ($mode -eq 'List') {
                $parameters.ListLanguages = $true
            } else {
                $languages = (($controls.LanguagesBox.Text -split ',') | ForEach-Object { $_.Trim() }) -join ','
                if ($languages -ne 'all' -and $languages -notmatch '^[a-zA-Z]{2,3}(-[a-zA-Z0-9]+)*(,[a-zA-Z]{2,3}(-[a-zA-Z0-9]+)*)*$') {
                    throw 'Use comma-separated codes, for example hi,en or en-US, or all.'
                }
                if ($languages -eq 'all') { $languages = 'all' }
                $folder = $controls.FolderBox.Text.Trim()
                if (-not $folder -or -not [IO.Path]::IsPathRooted($folder)) { throw 'Choose an absolute output folder.' }
                $folder = [IO.Path]::GetFullPath($folder)
                $parameters.Languages = $languages
                $parameters.OutputFolder = $folder
                if ($controls.ManualBox.IsChecked) { $parameters.ManualOnly = $true }
                if ($controls.SrtFormat.IsChecked) { $parameters.Srt = $true }
                if ($controls.BatchMode.IsChecked) {
                    $parameters.AllVideos = $true
                }
                if ($controls.BatchMode.IsChecked -or ($languages -eq 'all' -and -not $controls.ManualBox.IsChecked)) {
                    $confirm = [Windows.MessageBox]::Show($window,
                        'This selection can send many requests and take a long time. Start small and stop if rate-limited. Continue?',
                        'Confirm download', 'YesNo', 'Warning')
                    if ($confirm -ne [Windows.MessageBoxResult]::Yes) { return }
                }
            }
        }

        $work = Join-Path ([IO.Path]::GetTempPath()) ('yt-subs-gui-' + [Guid]::NewGuid().ToString('N'))
        $null = [IO.Directory]::CreateDirectory($work)
        $out = Join-Path $work 'output.log'
        $err = Join-Path $work 'errors.log'
        $taskFile = Join-Path $work 'task.json'
        $resultFile = Join-Path $work 'exit-code.txt'
        try {
            Write-TaskFile $taskFile $parameters
            $exe = Join-Path $PSHOME 'powershell.exe'
            if (-not (Test-Path -LiteralPath $exe)) { $exe = (Get-Command powershell.exe -CommandType Application).Source }
            # Paths are quoted as process arguments; user input is never script code.
            $launchArguments = @('-NoProfile','-NonInteractive','-OutputFormat','Text','-ExecutionPolicy','RemoteSigned','-File',('"' + $worker + '"'),'-TaskFile',('"' + $taskFile + '"'))
            $process = Start-Process -FilePath $exe -ArgumentList $launchArguments -WindowStyle Hidden -RedirectStandardOutput $out -RedirectStandardError $err -PassThru
            # Cache an OS handle while the process is alive for reliable fallback status.
            try { $null = $process.Handle } catch { }
        } catch {
            Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue
            throw
        }
        $script:job = @{ process = $process; mode = $mode; folder = $work; stdout = $out; stderr = $err; result = $resultFile; stdoutReader = $null; stderrReader = $null }
        $script:stopping = $false
        Write-Activity ("`r`n--- " + $mode + " | " + (Get-Date -Format 'HH:mm:ss') + " ---`r`n")
        Set-Busy $true
        $controls.StatusText.Text = switch ($mode) {
            'Download' { 'Downloading available subtitles...' }
            'List' { 'Checking available tracks for the first item...' }
            'Test' { 'Checking local tools (offline)...' }
        }
    } catch {
        Show-Notice $_.Exception.Message
    }
}

$timer = New-Object Windows.Threading.DispatcherTimer
$timer.Interval = [TimeSpan]::FromMilliseconds(250)
$timer.Add_Tick({
    if (-not $script:job) { return }
    Read-JobOutput
    if ($script:job.process.HasExited) {
        $script:job.process.WaitForExit()
        Read-JobOutput
        $code = Get-TaskExitCode $script:job
        $mode = $script:job.mode
        $wasStopped = $script:stopping
        Close-JobFiles
        Set-Busy $false
        if ($wasStopped) {
            $controls.StatusText.Text = 'Stopped. Completed files are kept.'
        } elseif ($null -eq $code) {
            $controls.StatusText.Text = 'The worker ended without a completion status. Check the log and output files.'
        } elseif ($code -eq 0) {
            $controls.ProgressBar.Value = 100
            $controls.StatusText.Text = switch ($mode) {
                'Download' { 'Finished checking captions. Open the output folder to verify files.' }
                'List' { 'Language check complete. See the activity log.' }
                'Test' { 'Offline self-test finished. Check the activity log for the result.' }
            }
        } else {
            $controls.StatusText.Text = "Stopped with an error (exit $code). Read the log. For HTTP 429, pause requests."
        }
        Write-Activity ("`r`n" + $controls.StatusText.Text + "`r`n")
    }
})
$controls.PasteButton.Add_Click({
    try {
        if ([Windows.Clipboard]::ContainsText()) { $controls.UrlBox.Text = [Windows.Clipboard]::GetText().Trim() }
    } catch { Show-Notice 'Unable to read the clipboard. Paste using Ctrl+V instead.' }
})
$controls.BothButton.Add_Click({ $controls.LanguagesBox.Text = 'hi,en' })
$controls.HindiButton.Add_Click({ $controls.LanguagesBox.Text = 'hi' })
$controls.EnglishButton.Add_Click({ $controls.LanguagesBox.Text = 'en' })
$controls.BrowseButton.Add_Click({
    $dialog = New-Object System.Windows.Forms.FolderBrowserDialog
    try {
        if (Test-Path -LiteralPath $controls.FolderBox.Text -PathType Container) { $dialog.SelectedPath = $controls.FolderBox.Text }
        $dialog.Description = 'Choose a folder for subtitle files'
        if ($dialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) { $controls.FolderBox.Text = $dialog.SelectedPath }
    } finally { $dialog.Dispose() }
})
$controls.OpenFolderButton.Add_Click({
    try {
        $path = $controls.FolderBox.Text.Trim()
        if (-not $path -or -not [IO.Path]::IsPathRooted($path)) { throw 'Choose a valid absolute folder first.' }
        if (-not (Test-Path -LiteralPath $path -PathType Container)) { throw 'The folder does not exist yet. Download subtitles or choose an existing folder.' }
        Invoke-Item -LiteralPath $path
    } catch { Show-Notice $_.Exception.Message }
})
$controls.DownloadButton.Add_Click({ Start-Task Download })
$controls.ListButton.Add_Click({ Start-Task List })
$controls.TestButton.Add_Click({ Start-Task Test })
$controls.StopButton.Add_Click({ Stop-CurrentJob })
$controls.CopyButton.Add_Click({
    try { if ($controls.LogBox.Text) { [Windows.Clipboard]::SetText($controls.LogBox.Text) } }
    catch { Show-Notice 'Unable to copy the log. Select and copy the text manually.' }
})
$controls.ClearButton.Add_Click({ $controls.LogBox.Clear() })
$controls.RefreshButton.Add_Click({ Refresh-Tools })
$controls.HelpButton.Add_Click({
    try { Invoke-Item -LiteralPath (Join-Path $PSScriptRoot 'USAGE.md') }
    catch { Show-Notice 'Open USAGE.md in your favorite text editor.' }
})
$window.Add_Closing({
    param($sender, $eventArgs)
    if ($script:job -and -not $script:job.process.HasExited) {
        $answer = [Windows.MessageBox]::Show($window, 'Stop the current task and close?', 'Close downloader', 'YesNo', 'Question')
        if ($answer -ne [Windows.MessageBoxResult]::Yes) { $eventArgs.Cancel = $true; return }
        Stop-CurrentJob
        if (-not $script:job.process.HasExited) { $eventArgs.Cancel = $true; return }
    }
    $timer.Stop()
    Close-JobFiles
})
Refresh-Tools
if ($SmokeTest) {
    # No network or dependencies needed: validate XAML and task-file round trip.
    $sample = @{ Url = 'https://www.youtube.com/watch?v=example'; Languages = 'hi,en'; OutputFolder = "C:\Captions & notes\O'Neil"; Srt = $true }
    $temp = Join-Path ([IO.Path]::GetTempPath()) ('yt-gui-smoke-' + [Guid]::NewGuid().ToString('N'))
    $null = [IO.Directory]::CreateDirectory($temp)
    try {
        $taskFile = Join-Path $temp 'task.json'
        Write-TaskFile $taskFile $sample
        $roundtrip = [IO.File]::ReadAllText($taskFile) | ConvertFrom-Json
        if ($roundtrip.OutputFolder -cne $sample.OutputFolder -or
            $roundtrip.Url -cne $sample.Url -or -not $roundtrip.Srt) {
            throw 'Task payload round-trip failed.'
        }
        $status = Join-Path $temp 'exit-code.txt'
        $fakeJob = @{ result = $status; process = [pscustomobject]@{ ExitCode = $null } }
        if ($null -ne (Get-TaskExitCode $fakeJob)) { throw 'Missing result was not detected.' }
        [IO.File]::WriteAllText($status, '0')
        if ((Get-TaskExitCode $fakeJob) -ne 0) { throw 'Success status failed.' }
        [IO.File]::WriteAllText($status, '7')
        if ((Get-TaskExitCode $fakeJob) -ne 7) { throw 'Failure status failed.' }
        [IO.File]::WriteAllText($status, 'invalid')
        if ($null -ne (Get-TaskExitCode $fakeJob)) { throw 'Invalid result was not detected.' }
        $fakeJob.process.ExitCode = 9
        if ((Get-TaskExitCode $fakeJob) -ne 9) { throw 'Process fallback status failed.' }
    } finally {
        Remove-Item -LiteralPath $temp -Recurse -Force -ErrorAction SilentlyContinue
    }
    Write-Host 'GUI SMOKE TEST PASSED (XAML, task payload, exit-status handling; no YouTube requests).'
    return
}
$timer.Start()
$null = $window.ShowDialog()
