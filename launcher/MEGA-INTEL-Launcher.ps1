# MEGA INTEL - launcher simples
# Abre com duplo clique em JOGAR.cmd (ou: powershell -ExecutionPolicy Bypass -File MEGA-INTEL-Launcher.ps1)
# Um botao de play, a pasta do jogo, a resolucao/modo de tela, e o lembrete: F10 configura, F9 mostra o desempenho.

param([switch]$SelfTest)

Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase
Add-Type -AssemblyName System.Windows.Forms

# A raiz do pacote: a pasta com options.ini / series-s.cmd / game-dir.txt (o .ps1 pode estar em bin\).
function Find-PackageRoot {
    $d = $PSScriptRoot
    for ($i = 0; $i -lt 4 -and $d; $i++) {
        if ((Test-Path (Join-Path $d 'options.ini')) -or (Test-Path (Join-Path $d 'game-dir.txt')) -or (Test-Path (Join-Path $d 'series-s.cmd'))) { return $d }
        $d = Split-Path -Parent $d
    }
    return $PSScriptRoot
}
$root = Find-PackageRoot
$gameFile = Join-Path $root 'game-dir.txt'

$bg = @(
    (Join-Path $PSScriptRoot 'launcher-bg.png'),
    (Join-Path $PSScriptRoot '..\assets\launcher-bg.png'),
    (Join-Path $PSScriptRoot 'assets\launcher-bg.png'),
    (Join-Path $root 'launcher-bg.png')
) | Where-Object { $_ -and (Test-Path -LiteralPath $_) } | Select-Object -First 1

$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="MEGA INTEL" Width="920" Height="560"
        WindowStartupLocation="CenterScreen" ResizeMode="CanMinimize"
        FontFamily="Segoe UI">
  <Grid>
    <Border>
      <Border.Background>
        <LinearGradientBrush StartPoint="0,0" EndPoint="0,1">
          <GradientStop Color="#B3050A12" Offset="0" />
          <GradientStop Color="#D9050A12" Offset="0.55" />
          <GradientStop Color="#F2050A12" Offset="1" />
        </LinearGradientBrush>
      </Border.Background>
      <Grid Margin="48,36,48,32">
        <Grid.RowDefinitions>
          <RowDefinition Height="*" />
          <RowDefinition Height="Auto" />
          <RowDefinition Height="Auto" />
        </Grid.RowDefinitions>

        <StackPanel Grid.Row="0" VerticalAlignment="Bottom">
          <TextBlock Text="MEGA INTEL" FontSize="52" FontWeight="Bold" Foreground="#FFF6F1E7" />
          <TextBlock Text="Xbox Series no PC - build para Intel Arc" FontSize="16" Foreground="#BFF6F1E7" Margin="2,2,0,0" />
        </StackPanel>

        <Grid Grid.Row="1" Margin="0,26,0,0">
          <Grid.ColumnDefinitions>
            <ColumnDefinition Width="Auto" />
            <ColumnDefinition Width="*" />
          </Grid.ColumnDefinitions>

          <Button x:Name="PlayButton" Grid.Column="0" Width="300" Height="64" Cursor="Hand"
                  Background="#F49AC1" Foreground="#1C1116" FontSize="22" FontWeight="Bold">
            <Button.Template>
              <ControlTemplate TargetType="Button">
                <Border x:Name="b" CornerRadius="12" Background="{TemplateBinding Background}">
                  <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center" />
                </Border>
                <ControlTemplate.Triggers>
                  <Trigger Property="IsMouseOver" Value="True">
                    <Setter TargetName="b" Property="Background" Value="#FFB7D2" />
                  </Trigger>
                  <Trigger Property="IsPressed" Value="True">
                    <Setter TargetName="b" Property="Background" Value="#D97FA6" />
                  </Trigger>
                </ControlTemplate.Triggers>
              </ControlTemplate>
            </Button.Template>
            &#x25B6;  JOGAR
          </Button>

          <StackPanel Grid.Column="1" Margin="18,0,0,0" VerticalAlignment="Center">
            <StackPanel Orientation="Horizontal">
              <Button x:Name="FolderButton" Height="34" Width="220" HorizontalAlignment="Left" Cursor="Hand"
                      Background="#22FFFFFF" Foreground="#FFF6F1E7" BorderBrush="#55F6F1E7" FontSize="14">
                <Button.Template>
                  <ControlTemplate TargetType="Button">
                    <Border x:Name="b" CornerRadius="8" Background="{TemplateBinding Background}"
                            BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="1">
                      <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center" />
                    </Border>
                    <ControlTemplate.Triggers>
                      <Trigger Property="IsMouseOver" Value="True">
                        <Setter TargetName="b" Property="Background" Value="#33FFFFFF" />
                      </Trigger>
                    </ControlTemplate.Triggers>
                  </ControlTemplate>
                </Button.Template>
                Escolher pasta do jogo
              </Button>
              <Button x:Name="MemoryButton" Height="34" Width="240" Margin="10,0,0,0" Cursor="Hand"
                      Background="#22FFFFFF" Foreground="#FFF6F1E7" BorderBrush="#55F6F1E7" FontSize="14">
                <Button.Template>
                  <ControlTemplate TargetType="Button">
                    <Border x:Name="b" CornerRadius="8" Background="{TemplateBinding Background}"
                            BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="1">
                      <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center" />
                    </Border>
                    <ControlTemplate.Triggers>
                      <Trigger Property="IsMouseOver" Value="True">
                        <Setter TargetName="b" Property="Background" Value="#33FFFFFF" />
                      </Trigger>
                    </ControlTemplate.Triggers>
                  </ControlTemplate>
                </Button.Template>
                Fechar apps em segundo plano
              </Button>
            </StackPanel>

            <StackPanel Orientation="Horizontal" Margin="2,10,0,0">
              <TextBlock Text="Resolu&#xE7;&#xE3;o" FontSize="13" Foreground="#CFF6F1E7" VerticalAlignment="Center" />
              <ComboBox x:Name="ResolutionBox" Width="150" Height="26" Margin="8,0,0,0" FontSize="12" />
              <CheckBox x:Name="FullscreenBox" Content="Tela cheia sem bordas" IsChecked="True" FontSize="13"
                        Foreground="#CFF6F1E7" Margin="16,0,0,0" VerticalAlignment="Center" />
            </StackPanel>

            <TextBlock x:Name="GamePathText" Text="(nenhuma pasta escolhida)" FontSize="12"
                       Foreground="#AFF6F1E7" Margin="2,8,0,0" TextWrapping="Wrap" MaxWidth="470" HorizontalAlignment="Left" />
            <TextBlock x:Name="MemoryText" Text="" FontSize="12"
                       Foreground="#AFF6F1E7" Margin="2,4,0,0" TextWrapping="Wrap" MaxWidth="470" HorizontalAlignment="Left" />
          </StackPanel>
        </Grid>

        <StackPanel Grid.Row="2" Orientation="Horizontal" Margin="0,22,0,0">
          <TextBlock FontSize="13" Foreground="#CFF6F1E7">
            <Run FontWeight="Bold" Foreground="#F49AC1">F10</Run> configura&#xE7;&#xF5;es e
            <Run FontWeight="Bold" Foreground="#F49AC1">F9</Run> desempenho, dentro do jogo
          </TextBlock>
        </StackPanel>
      </Grid>
    </Border>
  </Grid>
</Window>
'@

$reader = New-Object System.Xml.XmlNodeReader ([xml]$xaml)
$window = [Windows.Markup.XamlReader]::Load($reader)

if ($bg) {
    $bmp = New-Object Windows.Media.Imaging.BitmapImage
    $bmp.BeginInit()
    $bmp.CacheOption = 'OnLoad'
    $bmp.UriSource = [uri]$bg
    $bmp.EndInit()
    $brush = New-Object Windows.Media.ImageBrush($bmp)
    $brush.Stretch = 'UniformToFill'
    $window.Background = $brush
} else {
    $window.Background = [Windows.Media.Brushes]::Black
}

$play = $window.FindName('PlayButton')
$folderBtn = $window.FindName('FolderButton')
$pathText = $window.FindName('GamePathText')
$memBtn = $window.FindName('MemoryButton')
$memText = $window.FindName('MemoryText')
$resBox = $window.FindName('ResolutionBox')
$fsBox = $window.FindName('FullscreenBox')

# Resolucoes: a do monitor em primeiro lugar (detectada), depois as que o jogo aceita.
$screen = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
$native = '{0}x{1}' -f $screen.Width, $screen.Height
$resolutions = @($native, '3840x2160', '5120x1440', '3440x1440', '2560x1440', '1920x1080', '1664x936', '1280x720') |
    Select-Object -Unique
foreach ($r in $resolutions) { [void]$resBox.Items.Add($r) }
$resBox.SelectedItem = $native

function Show-GamePath {
    if (Test-Path -LiteralPath $gameFile) {
        $dir = (Get-Content -LiteralPath $gameFile -TotalCount 1).Trim()
        $exe = Join-Path $dir 'game_scarlett_master.exe'
        if ($dir -and (Test-Path -LiteralPath $exe)) {
            $pathText.Text = $dir
            $pathText.Foreground = [Windows.Media.BrushConverter]::new().ConvertFromString('#AFF6F1E7')
            return $dir
        }
        $pathText.Text = "$dir  (sem game_scarlett_master.exe - escolha de novo)"
        $pathText.Foreground = [Windows.Media.BrushConverter]::new().ConvertFromString('#FFFF9A9A')
        return $null
    }
    $pathText.Text = '(nenhuma pasta escolhida)'
    return $null
}

function Select-GameFolder {
    $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
    $dlg.Description = 'Escolha a pasta com o game_scarlett_master.exe'
    $dlg.UseDescriptionForTitle = $true
    if (Test-Path -LiteralPath $gameFile) {
        $cur = (Get-Content -LiteralPath $gameFile -TotalCount 1).Trim()
        if (Test-Path -LiteralPath $cur) { $dlg.SelectedPath = $cur }
    }
    if ($dlg.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        Set-Content -LiteralPath $gameFile -Value $dlg.SelectedPath.Trim()
        return $dlg.SelectedPath.Trim()
    }
    return $null
}

# Grava pares LARP_* no campo `advanced` do launcher.ini (o launch2.ps1 limpa o
# ambiente e aplica esses depois, entao e o jeito certo de passar por aqui).
function Set-LaunchPairs {
    param([System.Collections.Specialized.OrderedDictionary]$Pairs)
    $own = Join-Path $root 'launcher.ini'
    $lines = if (Test-Path -LiteralPath $own) { @(Get-Content -LiteralPath $own) } else { @('series-s') }
    if (-not $lines -or $lines.Count -eq 0) { $lines = @('series-s') }
    $adv = -1
    $map = [ordered]@{}
    for ($i = 1; $i -lt $lines.Count; $i++) {
        if ($lines[$i] -match '^\s*advanced\s*=\s*(.*)$') {
            $adv = $i
            foreach ($pair in ($Matches[1] -split ';')) {
                $t = $pair.Trim()
                if (-not $t) { continue }
                $kv = $t -split '=', 2
                if ($kv.Count -eq 2) { $map[$kv[0].Trim().ToUpperInvariant()] = $kv[1].Trim() }
            }
        }
    }
    foreach ($k in $Pairs.Keys) { $map[$k] = $Pairs[$k] }
    $joined = (@($map.Keys) | ForEach-Object { "$_=$($map[$_])" }) -join ';'
    if ($adv -ge 0) { $lines[$adv] = "advanced = $joined" } else { $lines += "advanced = $joined" }
    Set-Content -LiteralPath $own -Value $lines
}

$folderBtn.Add_Click({
    [void](Select-GameFolder)
    [void](Show-GamePath)
})

$memBtn.Add_Click({
    # Apps opcionais que pesam na RAM. Nada de servicos ou processos do sistema.
    $heavyApps = @('chrome', 'msedge', 'firefox', 'opera', 'brave', 'discord', 'spotify', 'telegram',
        'whatsapp', 'slack', 'teams', 'ms-teams', 'zoom', 'obs64', 'epicgameslauncher', 'battle.net')
    $before = (Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory
    $stopped = New-Object System.Collections.Generic.List[string]
    foreach ($n in $heavyApps) {
        Get-Process -Name $n -ErrorAction SilentlyContinue | ForEach-Object {
            try {
                Stop-Process -Id $_.Id -Force -ErrorAction Stop
                $stopped.Add($_.ProcessName)
            } catch { }
        }
    }
    Start-Sleep -Milliseconds 800
    $after = (Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory
    $freed = [math]::Round(($after - $before) / 1MB)
    $memText.Text = if ($stopped.Count) {
        'Fechei: ' + (($stopped | Sort-Object -Unique) -join ', ') + "  ($freed MB livres a mais)"
    } else {
        "Nada pesado estava aberto ($freed MB)"
    }
})

$play.Add_Click({
    $dir = Show-GamePath
    if (-not $dir) { $dir = Select-GameFolder }
    if (-not $dir) { return }
    $launch = Join-Path $root 'bin\launch2.ps1'
    if (-not (Test-Path -LiteralPath $launch)) { $launch = Join-Path $root 'bin\launch.ps1' }
    if (-not (Test-Path -LiteralPath $launch)) {
        [Windows.MessageBox]::Show("Nao achei bin\launch2.ps1 em $root", 'MEGA INTEL') | Out-Null
        return
    }
    $pairs = [ordered]@{
        RESOLUTION   = [string]$resBox.SelectedItem
        DISPLAY_MODE = if ($fsBox.IsChecked) { 'borderless' } else { 'window' }
    }
    try {
        Set-LaunchPairs -Pairs $pairs
    } catch {
        [Windows.MessageBox]::Show("Nao consegui gravar launcher.ini: $($_.Exception.Message)", 'MEGA INTEL') | Out-Null
        return
    }
    Start-Process -FilePath 'powershell.exe' -ArgumentList @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$launch`"", '-SeriesS') -WorkingDirectory $root
    $window.Close()
})

[void](Show-GamePath)

if ($SelfTest) {
    Write-Host 'raiz do pacote:' $root
    Write-Host 'imagem:' $bg
    Write-Host 'jogo:' (Show-GamePath)
    Write-Host ('resolucoes: ' + ($resolutions -join ', ') + ' (nativa ' + $native + ')')
    $window.Close()
    return
}

[void]$window.ShowDialog()
