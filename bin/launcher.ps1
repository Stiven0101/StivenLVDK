# StivenLarp Launcher - escolhe console, gerador de quadros, multiplicador e preset, e abre o jogo.
# Aberto por "StivenLarp Launcher.cmd". Escreve so: data\7952987A\settings.ini (frame_generator e
# frame_generation), bin\sm86\dlssg_sm86.ini (Preset) e bin\launcher.json (ultimas escolhas).
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase
$ErrorActionPreference = 'Stop'
$bin  = $PSScriptRoot
$here = Split-Path -Parent $bin
$settingsIni = Join-Path $here 'data\7952987A\settings.ini'
$sm86Ini     = Join-Path $bin 'sm86\dlssg_sm86.ini'
$stateFile   = Join-Path $bin 'launcher.json'
$appVersion  = '1.6'   # versao deste pacote: suba a cada Release (tag vX.Y no GitHub)
$releasesUrl = 'https://github.com/Stiven0101/StivenLarpVI/releases/latest'

$state = @{ console = 'S'; mode = 'dlss'; mult = '3x'; preset = 'A' }
if (Test-Path $stateFile) {
    try { (Get-Content $stateFile -Raw | ConvertFrom-Json).PSObject.Properties | ForEach-Object { $state[$_.Name] = $_.Value } } catch {}
}

[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="StivenLarp" Width="900" Height="1010" WindowStartupLocation="CenterScreen"
        ResizeMode="CanMinimize" Background="#0B0B0F" FontFamily="Segoe UI" Foreground="#F2F2F5">
  <Window.Resources>
    <SolidColorBrush x:Key="Pink" Color="#FF2E88"/>
    <SolidColorBrush x:Key="PinkSoft" Color="#FF8CC2"/>
    <SolidColorBrush x:Key="Card" Color="#15151C"/>
    <SolidColorBrush x:Key="Line" Color="#2A2A36"/>
    <SolidColorBrush x:Key="Muted" Color="#A3A3B5"/>

    <!-- botao de opcao em forma de cartao -->
    <Style x:Key="CardOption" TargetType="RadioButton">
      <Setter Property="Foreground" Value="#F2F2F5"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Margin" Value="0,0,10,10"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="RadioButton">
            <Border x:Name="b" Background="{StaticResource Card}" BorderBrush="{StaticResource Line}"
                    BorderThickness="1.5" CornerRadius="12" Padding="14,10">
              <ContentPresenter/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="b" Property="BorderBrush" Value="#7A2A55"/>
              </Trigger>
              <Trigger Property="IsChecked" Value="True">
                <Setter TargetName="b" Property="BorderBrush" Value="#FF2E88"/>
                <Setter TargetName="b" Property="Background" Value="#24121C"/>
              </Trigger>
              <Trigger Property="IsEnabled" Value="False">
                <Setter TargetName="b" Property="Opacity" Value="0.35"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <Style x:Key="Pill" TargetType="RadioButton" BasedOn="{StaticResource CardOption}">
      <Setter Property="Margin" Value="0,0,8,0"/>
      <Setter Property="MinWidth" Value="58"/>
      <Setter Property="HorizontalContentAlignment" Value="Center"/>
    </Style>

    <Style x:Key="Section" TargetType="TextBlock">
      <Setter Property="Foreground" Value="{StaticResource PinkSoft}"/>
      <Setter Property="FontSize" Value="12"/>
      <Setter Property="FontWeight" Value="Bold"/>
      <Setter Property="Margin" Value="0,14,0,8"/>
    </Style>
    <Style x:Key="Title" TargetType="TextBlock">
      <Setter Property="FontSize" Value="16"/>
      <Setter Property="FontWeight" Value="SemiBold"/>
    </Style>
    <Style x:Key="Hint" TargetType="TextBlock">
      <Setter Property="Foreground" Value="{StaticResource Muted}"/>
      <Setter Property="FontSize" Value="12.5"/>
      <Setter Property="TextWrapping" Value="Wrap"/>
      <Setter Property="Margin" Value="0,3,0,0"/>
    </Style>

    <Style x:Key="Btn" TargetType="Button">
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Foreground" Value="#F2F2F5"/>
      <Setter Property="FontSize" Value="13"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="b" Background="{StaticResource Card}" BorderBrush="{StaticResource Line}"
                    BorderThickness="1.5" CornerRadius="10" Padding="16,10">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="b" Property="BorderBrush" Value="#FF2E88"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
  </Window.Resources>

  <Grid Margin="28,22,28,20">
    <Grid.RowDefinitions>
      <RowDefinition Height="Auto"/>
      <RowDefinition Height="*"/>
      <RowDefinition Height="Auto"/>
      <RowDefinition Height="Auto"/>
    </Grid.RowDefinitions>

    <!-- cabecalho -->
    <Grid Grid.Row="0">
    <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
    <Border Grid.Column="1" Background="{StaticResource Card}" BorderBrush="{StaticResource Line}" BorderThickness="1"
            CornerRadius="12" Padding="14,10" VerticalAlignment="Top" Margin="16,8,0,0" Width="340">
      <StackPanel>
        <TextBlock Text="PASTA DO JOGO" Foreground="#FF8CC2" FontSize="11" FontWeight="Bold"/>
        <TextBlock x:Name="GameDirText" FontSize="12.5" Foreground="#F2F2F5" TextTrimming="CharacterEllipsis" Margin="0,4,0,8"/>
        <Button x:Name="BtnGameDir" Style="{StaticResource Btn}" Content="Trocar pasta" HorizontalAlignment="Left" FontSize="12"/>
      </StackPanel>
    </Border>
    <StackPanel Grid.Column="0">
      <Image x:Name="LogoImg" Height="128" HorizontalAlignment="Left" Margin="-4,-6,0,0" RenderOptions.BitmapScalingMode="HighQuality"/>
      <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,4,0,0"
                 Text="Feito para RTX série 3000. Escolha como jogar e clique em JOGAR."/>
    </StackPanel>
    </Grid>

    <ScrollViewer Grid.Row="1" VerticalScrollBarVisibility="Hidden" Margin="0,6,0,0">
      <StackPanel>

        <!-- gerador de quadros -->
        <TextBlock Style="{StaticResource Section}" Text="GERAÇÃO DE QUADROS"/>

        <RadioButton x:Name="ModeDlss" GroupName="mode" Style="{StaticResource CardOption}" Margin="0,0,0,10">
          <Grid>
            <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
            <StackPanel>
              <TextBlock Style="{StaticResource Title}" FontSize="19">
                <Run Text="MFG Super Motion"/><Run Text="  ·  DLSS Frame Generation" Foreground="#FF8CC2" FontSize="14"/>
              </TextBlock>
              <TextBlock Style="{StaticResource Hint}" Text="O DLSS Frame Generation da NVIDIA liberado na RTX 3060. Usa o movimento e a profundidade reais do jogo: a sensação de fluidez mais forte do StivenLarp, até 6x."/>
            </StackPanel>
            <Border Grid.Column="1" Background="#FF2E88" CornerRadius="8" Padding="10,4" VerticalAlignment="Top" Margin="12,2,0,0">
              <TextBlock Text="RECOMENDADO" FontSize="11" FontWeight="Bold" Foreground="#0B0B0F"/>
            </Border>
          </Grid>
        </RadioButton>

        <!-- preset do MFG Super Motion -->
        <Border x:Name="PresetBox" Background="#120E12" BorderBrush="#3A1A2C" BorderThickness="1" CornerRadius="12" Padding="16,6,16,12" Margin="18,0,0,12">
          <StackPanel>
            <TextBlock Style="{StaticResource Section}" Margin="0,8,0,8" Text="ESTILO DO MFG SUPER MOTION"/>
            <UniformGrid Columns="2">
              <RadioButton x:Name="PresetC" GroupName="preset" Style="{StaticResource CardOption}">
                <StackPanel>
                  <TextBlock Style="{StaticResource Title}" Text="Fluidez Máxima"/>
                  <TextBlock Style="{StaticResource Hint}" Text="O movimento mais liso possível. A imagem fica um pouco mais suave nas bordas e em fios finos."/>
                </StackPanel>
              </RadioButton>
              <RadioButton x:Name="PresetA" GroupName="preset" Style="{StaticResource CardOption}" Margin="0,0,0,10">
                <StackPanel>
                  <WrapPanel><TextBlock Style="{StaticResource Title}" Text="Fluidez alta, com imagem mais limpa" Margin="0,0,8,0"/><Border Background="#FF2E88" CornerRadius="6" Padding="6,1" VerticalAlignment="Center" Margin="0,2,0,0"><TextBlock Text="RECOMENDADO" FontSize="9.5" FontWeight="Bold" Foreground="#0B0B0F"/></Border></WrapPanel>
                  <TextBlock Style="{StaticResource Hint}" Text="Modelo completo: fios, bordas e o personagem mais definidos, com movimento um pouco menos suave."/>
                </StackPanel>
              </RadioButton>
            </UniformGrid>
          </StackPanel>
        </Border>

        <TextBlock Style="{StaticResource Section}" Text="OUTROS GERADORES"/>
        <UniformGrid Columns="3">
          <RadioButton x:Name="ModeNative" GroupName="mode" Style="{StaticResource CardOption}">
            <StackPanel>
              <TextBlock Style="{StaticResource Title}" Text="DLSS FG nativo"/>
              <TextBlock x:Name="NativeHint" Style="{StaticResource Hint}" Text="O da NVIDIA, sem nenhum mod, pelo Streamline. RTX 50 até 6x, RTX 40 em 2x."/>
            </StackPanel>
          </RadioButton>
          <RadioButton x:Name="ModeMvfg" GroupName="mode" Style="{StaticResource CardOption}">
            <StackPanel>
              <TextBlock Style="{StaticResource Title}" Text="MVFG"/>
              <TextBlock Style="{StaticResource Hint}" Text="O gerador próprio do larp, qualquer placa. Leve, mas as bordas podem quebrar. Até 6x."/>
            </StackPanel>
          </RadioButton>
          <RadioButton x:Name="ModeFsr" GroupName="mode" Style="{StaticResource CardOption}" Margin="0,0,0,10">
            <StackPanel>
              <TextBlock Style="{StaticResource Title}" Text="FSR 3 FG"/>
              <TextBlock Style="{StaticResource Hint}" Text="O da AMD, qualquer placa. Imagem boa e leve, mas só 2x."/>
            </StackPanel>
          </RadioButton>
        </UniformGrid>

        <!-- multiplicador e console -->
        <Grid Margin="0,4,0,0">
          <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
          <StackPanel Grid.Column="0">
            <TextBlock Style="{StaticResource Section}" Text="MULTIPLICADOR"/>
            <StackPanel x:Name="MultPanel" Orientation="Horizontal">
              <RadioButton GroupName="mult" Style="{StaticResource Pill}" Tag="2x"><TextBlock Text="2x" FontWeight="SemiBold"/></RadioButton>
              <RadioButton GroupName="mult" Style="{StaticResource Pill}" Tag="3x"><StackPanel Orientation="Horizontal"><TextBlock Text="3x" FontWeight="SemiBold" VerticalAlignment="Center"/><Border Background="#FF2E88" CornerRadius="6" Padding="6,1" Margin="8,0,0,0" VerticalAlignment="Center"><TextBlock Text="RECOMENDADO" FontSize="9.5" FontWeight="Bold" Foreground="#0B0B0F"/></Border></StackPanel></RadioButton>
              <RadioButton GroupName="mult" Style="{StaticResource Pill}" Tag="4x"><TextBlock Text="4x" FontWeight="SemiBold"/></RadioButton>
              <RadioButton GroupName="mult" Style="{StaticResource Pill}" Tag="5x"><TextBlock Text="5x" FontWeight="SemiBold"/></RadioButton>
              <RadioButton GroupName="mult" Style="{StaticResource Pill}" Tag="6x"><TextBlock Text="6x" FontWeight="SemiBold"/></RadioButton>
            </StackPanel>
            <TextBlock x:Name="MultHint" Style="{StaticResource Hint}" Margin="0,8,12,0"/>
          </StackPanel>
          <StackPanel Grid.Column="1">
            <TextBlock Style="{StaticResource Section}" Text="CONSOLE"/>
            <UniformGrid Columns="2">
              <RadioButton x:Name="ConS" GroupName="console" Style="{StaticResource CardOption}">
                <StackPanel>
                  <TextBlock Style="{StaticResource Title}" Text="Series S"/>
                  <TextBlock Style="{StaticResource Hint}" Text="Mais leve. Recomendado."/>
                </StackPanel>
              </RadioButton>
              <RadioButton x:Name="ConX" GroupName="console" Style="{StaticResource CardOption}" Margin="0,0,0,10">
                <StackPanel>
                  <TextBlock Style="{StaticResource Title}" Text="Series X"/>
                  <TextBlock Style="{StaticResource Hint}" Text="Gráficos base mais altos, mais pesado."/>
                </StackPanel>
              </RadioButton>
            </UniformGrid>
          </StackPanel>
        </Grid>

        <Border Background="#120E12" CornerRadius="10" Padding="14,10" Margin="0,8,0,0">
          <TextBlock Style="{StaticResource Hint}" Margin="0">
            <Run Text="Dicas:" Foreground="#FF8CC2" FontWeight="Bold"/>
            <Run Text=" o F10 dentro do jogo continua ajustando tudo na hora. Feche Discord e navegador para sobrar RAM. Se algo ficar estranho, use Restaurar padrão com o jogo fechado."/>
          </TextBlock>
        </Border>
      </StackPanel>
    </ScrollViewer>

    <!-- rodape -->
    <Grid Grid.Row="2" Margin="0,16,0,0">
      <Grid.ColumnDefinitions>
        <ColumnDefinition Width="Auto"/><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/>
      </Grid.ColumnDefinitions>
      <Button x:Name="BtnRestore" Grid.Column="0" Style="{StaticResource Btn}" Content="Restaurar padrão" Margin="0,0,10,0"/>
      <Button x:Name="BtnFolder" Grid.Column="1" Style="{StaticResource Btn}" Content="Abrir pasta"/>
      <StackPanel Grid.Column="2" VerticalAlignment="Center" Margin="16,0">
        <Button x:Name="UpdateBox" Cursor="Hand" Visibility="Collapsed" HorizontalAlignment="Left" Margin="0,0,0,4">
          <Button.Template>
            <ControlTemplate TargetType="Button">
              <Border x:Name="b" Background="#24121C" BorderBrush="#FF2E88" BorderThickness="1.5" CornerRadius="10" Padding="12,7">
                <StackPanel>
                  <TextBlock Text="{TemplateBinding Tag}" Foreground="#FF8CC2" FontWeight="Bold" FontSize="13"/>
                  <TextBlock Text="Clique para baixar a atualização no GitHub" Foreground="#A3A3B5" FontSize="11.5"/>
                </StackPanel>
              </Border>
              <ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="Background" Value="#3A1A2C"/></Trigger></ControlTemplate.Triggers>
            </ControlTemplate>
          </Button.Template>
        </Button>
        <TextBlock x:Name="Status" Style="{StaticResource Hint}" TextWrapping="Wrap"/>
      </StackPanel>
      <Button x:Name="BtnPlay" Grid.Column="3" Cursor="Hand">
        <Button.Template>
          <ControlTemplate TargetType="Button">
            <Border x:Name="b" CornerRadius="12" Padding="46,14">
              <Border.Background>
                <LinearGradientBrush StartPoint="0,0" EndPoint="1,1">
                  <GradientStop Color="#FF2E88" Offset="0"/><GradientStop Color="#C2186B" Offset="1"/>
                </LinearGradientBrush>
              </Border.Background>
              <TextBlock Text="JOGAR" FontSize="20" FontWeight="Black" Foreground="White"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="Opacity" Value="0.88"/></Trigger>
              <Trigger Property="IsEnabled" Value="False"><Setter TargetName="b" Property="Opacity" Value="0.4"/></Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Button.Template>
      </Button>
    </Grid>

    <!-- creditos -->
    <Border Grid.Row="3" BorderBrush="#2A2A36" BorderThickness="0,1,0,0" Margin="0,14,0,0" Padding="0,10,0,0">
      <StackPanel>
        <TextBlock FontSize="11.5" Foreground="#A3A3B5" TextWrapping="Wrap">
          <Run Text="StivenLarp" Foreground="#FF8CC2" FontWeight="Bold"/><Run x:Name="VerRun" Text="" Foreground="#FF8CC2"/><Run Text=" é um fork do Larp, adaptado para placas RTX 3000 (com o MFG Super Motion) e AMD (MVFG e FSR 3 FG)."/>
        </TextBlock>
        <TextBlock FontSize="11" Foreground="#7C7C8E" TextWrapping="Wrap" Margin="0,3,0,0">
          <Run Text="Créditos: Larp (LarpCity), o projeto original, GPL-3.0: "/><Hyperlink NavigateUri="https://github.com/larpcity/larp" Foreground="#FF8CC2">github.com/larpcity/larp</Hyperlink><Run Text="  ·  MFG Super Motion (dlssg_sm86) por sdli1995 (MIT)  ·  NVIDIA Streamline/DLSS."/>
        </TextBlock>
      </StackPanel>
    </Border>

    <!-- primeira vez: escolher a pasta do jogo -->
    <Border x:Name="Welcome" Grid.RowSpan="4" Background="#F20B0B0F" Visibility="Collapsed" Margin="-28,-22,-28,-20">
      <Border Background="#15151C" BorderBrush="#FF2E88" BorderThickness="1.5" CornerRadius="16"
              Width="560" Padding="34,30" HorizontalAlignment="Center" VerticalAlignment="Center">
        <StackPanel>
          <Image x:Name="WelcomeLogo" Height="160" HorizontalAlignment="Center" Margin="0,-6,0,10" RenderOptions.BitmapScalingMode="HighQuality"/>
          <TextBlock FontSize="34" FontWeight="Black" HorizontalAlignment="Center">
            <Run Text="Bem-vindo ao " Foreground="#F2F2F5"/><Run Text="Stiven" Foreground="#F2F2F5"/><Run Text="Larp" Foreground="#FF2E88"/>
          </TextBlock>
          <TextBlock Style="{StaticResource Hint}" FontSize="14" TextAlignment="Center" Margin="0,14,0,0"
                     Text="Para começar, escolha a pasta raiz do jogo: a pasta que tem o arquivo game_scarlett_master.exe."/>
          <TextBlock Style="{StaticResource Hint}" TextAlignment="Center" Margin="0,8,0,0"
                     Text="Isso só é pedido uma vez. Depois é só escolher como jogar e clicar em JOGAR."/>
          <Button x:Name="BtnWelcome" Style="{StaticResource Btn}" Margin="0,24,0,0" HorizontalAlignment="Center" FontSize="15">
            <TextBlock Text="Escolher pasta do jogo" FontWeight="SemiBold" Foreground="#FF8CC2"/>
          </Button>
          <TextBlock x:Name="WelcomeStatus" Style="{StaticResource Hint}" TextAlignment="Center" Foreground="#FF6B6B" Margin="0,12,0,0"/>
        </StackPanel>
      </Border>
    </Border>
  </Grid>
</Window>
'@

$win = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xaml))
$ui = @{}
'ModeDlss','ModeNative','NativeHint','ModeMvfg','ModeFsr','PresetBox','PresetC','PresetA','MultPanel','MultHint','ConS','ConX',
'BtnRestore','BtnFolder','BtnPlay','Status','UpdateBox','GameDirText','BtnGameDir','Welcome','BtnWelcome','WelcomeStatus' |
    ForEach-Object { $ui[$_] = $win.FindName($_) }

# logo e icone (bin\assets). Sem os arquivos, o launcher abre igual, so sem a imagem.
function Read-Image([string]$path) {
    if (-not (Test-Path $path)) { return $null }
    $b = New-Object Windows.Media.Imaging.BitmapImage
    $b.BeginInit(); $b.CacheOption = 'OnLoad'; $b.UriSource = [Uri]$path; $b.EndInit(); $b.Freeze(); $b
}
$logoImg = Read-Image (Join-Path $bin 'assets\logo.png')
if ($logoImg) { $win.FindName('LogoImg').Source = $logoImg; $win.FindName('WelcomeLogo').Source = $logoImg }
$win.AddHandler([Windows.Documents.Hyperlink]::RequestNavigateEvent, [Windows.Navigation.RequestNavigateEventHandler]{ param($s, $e) Start-Process $e.Uri.AbsoluteUri; $e.Handled = $true })
$iconFile = Join-Path $bin 'assets\icon.ico'
if (Test-Path $iconFile) { try { $win.Icon = [Windows.Media.Imaging.BitmapFrame]::Create([Uri]$iconFile) } catch {} }

# --- pasta do jogo (game-dir.txt, o mesmo arquivo que o configure.cmd escreve) ---
$gameDirFile = Join-Path $here 'game-dir.txt'
$gameExe = 'game_scarlett_master.exe'
function Get-GameDir {
    if (-not (Test-Path $gameDirFile)) { return $null }
    $d = (Get-Content $gameDirFile -TotalCount 1 -Encoding UTF8).Trim()
    if ($d -and (Test-Path (Join-Path $d $gameExe))) { $d } else { $null }
}
function Show-GameDir {
    $d = Get-GameDir
    if ($d) {
        $ui.GameDirText.Text = $d; $ui.GameDirText.ToolTip = $d
        $ui.Welcome.Visibility = 'Collapsed'; $ui.BtnPlay.IsEnabled = $true
    } else {
        $ui.GameDirText.Text = 'nenhuma pasta escolhida'
        $ui.Welcome.Visibility = 'Visible'; $ui.BtnPlay.IsEnabled = $false
    }
}
function Select-GameDir {
    Add-Type -AssemblyName System.Windows.Forms
    $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
    $dlg.Description = "Escolha a pasta raiz do jogo (a que tem o $gameExe)"
    $dlg.ShowNewFolderButton = $false
    $cur = Get-GameDir; if ($cur) { $dlg.SelectedPath = $cur }
    if ($dlg.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { return $null }
    $pick = $dlg.SelectedPath
    if (Test-Path (Join-Path $pick $gameExe)) { return $pick }
    # aceita tambem a pasta logo acima, se so uma subpasta tiver o jogo
    $sub = @(Get-ChildItem $pick -Directory -ErrorAction SilentlyContinue | Where-Object { Test-Path (Join-Path $_.FullName $gameExe) })
    if ($sub.Count -eq 1) { return $sub[0].FullName }
    throw "Não achei o $gameExe em $pick. Escolha a pasta que tem esse arquivo."
}
function Invoke-GameDirPick([System.Windows.Controls.TextBlock]$msg) {
    try {
        $d = Select-GameDir
        if (-not $d) { return }
        $d = (Resolve-Path $d).Path
        Set-Content -Path $gameDirFile -Value $d -Encoding UTF8
        $msg.Text = ''; $ui.Status.Text = 'Pasta do jogo salva.'
        Show-GameDir
    } catch { $msg.Text = $_.Exception.Message }
}
$ui.BtnWelcome.Add_Click({ Invoke-GameDirPick $ui.WelcomeStatus })
$ui.BtnGameDir.Add_Click({
    if (Test-GameOpen) { $ui.Status.Text = 'Feche o jogo antes de trocar a pasta.'; return }
    Invoke-GameDirPick $ui.Status
})
$multButtons = @($ui.MultPanel.Children)

# placa de video: o DLSS FG nativo precisa de RTX 40/50; o MFG Super Motion, de NVIDIA (feito para RTX 20/30)
$gpuNames = @(Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue | ForEach-Object { $_.Name }) -join ' / '
$gpu = @{
    Name   = $gpuNames
    Nvidia = $gpuNames -match 'NVIDIA'
    Rtx50  = $gpuNames -match 'RTX\s*50\d\d'
    Rtx40  = $gpuNames -match 'RTX\s*40\d\d'
}
if (-not ($gpu.Rtx40 -or $gpu.Rtx50)) {
    $ui.ModeNative.IsEnabled = $false
    $ui.NativeHint.Text = "Precisa de uma RTX 40 ou 50. Sua placa: $($gpu.Name)."
}
if (-not $gpu.Nvidia) {
    $ui.ModeDlss.IsEnabled = $false
    $ui.ModeDlss.ToolTip = "O MFG Super Motion usa o DLSS da NVIDIA. Sua placa: $($gpu.Name). Use MVFG ou FSR."
}

function Get-Mode { if ($ui.ModeDlss.IsChecked) { 'dlss' } elseif ($ui.ModeNative.IsChecked) { 'native' } elseif ($ui.ModeFsr.IsChecked) { 'fsr' } else { 'mvfg' } }
function Get-Mult { ($multButtons | Where-Object { $_.IsChecked } | Select-Object -First 1).Tag }

function Update-Ui {
    $mode = Get-Mode
    $ui.PresetBox.IsEnabled = ($mode -eq 'dlss')
    $ui.PresetBox.Opacity = if ($mode -eq 'dlss') { 1 } else { 0.4 }
    foreach ($b in $multButtons) {
        $only2x = ($mode -eq 'fsr') -or ($mode -eq 'native' -and -not $gpu.Rtx50)
        $b.IsEnabled = (-not $only2x -or $b.Tag -eq '2x')
        if ($only2x -and $b.Tag -eq '2x') { $b.IsChecked = $true }
    }
    $ui.MultHint.Text = switch ($mode) {
        'fsr'  { 'O FSR gera só 1 quadro a cada quadro do jogo: fica em 2x.' }
        'native' { if ($gpu.Rtx50) { 'RTX 50: o multiplicador nativo vai até 6x.' } else { 'RTX 40: o DLSS FG nativo gera 1 quadro por quadro (2x).' } }
        'dlss' { '3x é o equilíbrio testado no seu PC. Acima disso a imagem gerada ganha mais defeitos.' }
        default { '3x é o equilíbrio testado no seu PC.' }
    }
}

# estado inicial
switch ($state.mode) { 'mvfg' { $ui.ModeMvfg.IsChecked = $true } 'fsr' { $ui.ModeFsr.IsChecked = $true } 'native' { $ui.ModeNative.IsChecked = $true } default { $ui.ModeDlss.IsChecked = $true } }
if (-not $ui.ModeNative.IsEnabled -and $ui.ModeNative.IsChecked) { $ui.ModeDlss.IsChecked = $true }
if (-not $ui.ModeDlss.IsEnabled -and $ui.ModeDlss.IsChecked) { $ui.ModeMvfg.IsChecked = $true }
if ($state.preset -eq 'A') { $ui.PresetA.IsChecked = $true } else { $ui.PresetC.IsChecked = $true }
if ($state.console -eq 'X') { $ui.ConX.IsChecked = $true } else { $ui.ConS.IsChecked = $true }
($multButtons | Where-Object { $_.Tag -eq $state.mult } | Select-Object -First 1 | ForEach-Object { $_.IsChecked = $true })
if (-not (Get-Mult)) { $multButtons[1].IsChecked = $true }
foreach ($r in @($ui.ModeDlss, $ui.ModeNative, $ui.ModeMvfg, $ui.ModeFsr)) { $r.Add_Checked({ Update-Ui }) }
Update-Ui
Show-GameDir
if ($env:STIVENLARP_LAUNCHER_FORCE_WELCOME) { $ui.Welcome.Visibility = 'Visible' }   # so para conferir o visual

function Set-IniValue([string]$path, [string]$key, [string]$value, [string]$sep) {
    $text = [IO.File]::ReadAllText($path)
    $pattern = '(?m)^' + [regex]::Escape($key) + '\s*=[^\r\n]*'
    if (-not [regex]::IsMatch($text, $pattern)) { throw "$key não encontrado em $path" }
    $text = [regex]::Replace($text, $pattern, "$key$sep$value")
    [IO.File]::WriteAllText($path, $text)
}

function Test-GameOpen { [bool](Get-Process larp -ErrorAction SilentlyContinue) }

function Get-HagsState {
    # ETAPA 32: pergunta ao driver (D3DKMT, WDDM 2.7) se o Agendamento de GPU esta ligado de verdade.
    # So o registro (HwSchMode) dava falso "desligado" quando o valor nao existe (ligado por padrao no Windows 11).
    # 'on' | 'off' | 'reboot' (ligado nas configuracoes, falta reiniciar) | 'unknown'
    $reg = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers' -Name HwSchMode -ErrorAction SilentlyContinue).HwSchMode
    $live = $null
    try {
        if (-not ('StivenHags' -as [type])) {
            Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class StivenHags {
    [StructLayout(LayoutKind.Sequential)] struct ADAPTERINFO { public uint hAdapter; public uint LuidLow; public int LuidHigh; public uint NumOfSources; public int Precise; }
    [StructLayout(LayoutKind.Sequential)] struct ENUM2 { public uint NumAdapters; public IntPtr pAdapters; }
    [StructLayout(LayoutKind.Sequential)] struct QUERY { public uint hAdapter; public int Type; public IntPtr pData; public uint Size; }
    [StructLayout(LayoutKind.Sequential)] struct CLOSE { public uint hAdapter; }
    [DllImport("gdi32.dll")] static extern int D3DKMTEnumAdapters2(ref ENUM2 e);
    [DllImport("gdi32.dll")] static extern int D3DKMTQueryAdapterInfo(ref QUERY q);
    [DllImport("gdi32.dll")] static extern int D3DKMTCloseAdapter(ref CLOSE c);
    // -1: nenhum adaptador respondeu; 0: suportado e desligado; 1: ligado
    public static int Query() {
        ENUM2 e = new ENUM2();
        if (D3DKMTEnumAdapters2(ref e) != 0 || e.NumAdapters == 0) return -1;
        int sz = Marshal.SizeOf(typeof(ADAPTERINFO));
        e.pAdapters = Marshal.AllocHGlobal(sz * (int)e.NumAdapters);
        int result = -1;
        try {
            if (D3DKMTEnumAdapters2(ref e) != 0) return -1;
            IntPtr caps = Marshal.AllocHGlobal(4);
            try {
                for (int i = 0; i < e.NumAdapters; i++) {
                    ADAPTERINFO a = (ADAPTERINFO)Marshal.PtrToStructure(new IntPtr(e.pAdapters.ToInt64() + i * sz), typeof(ADAPTERINFO));
                    Marshal.WriteInt32(caps, 0);
                    QUERY q = new QUERY(); q.hAdapter = a.hAdapter; q.Type = 70; q.pData = caps; q.Size = 4;   // KMTQAITYPE_WDDM_2_7_CAPS
                    if (D3DKMTQueryAdapterInfo(ref q) == 0) {
                        int v = Marshal.ReadInt32(caps);
                        if ((v & 1) != 0) { if ((v & 2) != 0) result = 1; else if (result < 0) result = 0; }   // HwSchSupported, HwSchEnabled
                    }
                    CLOSE c = new CLOSE(); c.hAdapter = a.hAdapter; D3DKMTCloseAdapter(ref c);
                }
            } finally { Marshal.FreeHGlobal(caps); }
        } finally { Marshal.FreeHGlobal(e.pAdapters); }
        return result;
    }
}
'@
        }
        $live = [StivenHags]::Query()
    } catch { $live = $null }
    if ($env:STIVENLARP_LAUNCHER_FAKE_HAGS) { return $env:STIVENLARP_LAUNCHER_FAKE_HAGS }   # so para testar os avisos
    if ($live -eq 1) { return 'on' }
    if ($live -eq 0) { if ($reg -eq 2) { return 'reboot' } else { return 'off' } }
    # o driver nao respondeu: so o registro decide, e so 1 (desligado de proposito) conta como desligado
    if ($reg -eq 2) { return 'on' }
    if ($reg -eq 1) { return 'off' }
    return 'unknown'
}

$ui.BtnPlay.Add_Click({
    try {
        if (Test-GameOpen) { $ui.Status.Text = 'O jogo já está aberto.'; return }
        if (-not (Test-Path (Join-Path $bin 'larp.exe'))) {
            # ETAPA 26: codigo-fonte do GitHub no lugar do pacote da Release
            $url = 'https://github.com/Stiven0101/StivenLarpVI/releases/latest'
            $msg = "Falta o bin\larp.exe: esta pasta é o código-fonte do StivenLarp, não o pacote para jogar.`n`nBaixe o StivenLarp-vX.Y.zip em Assets, na página de Releases, e use a pasta dele.`n`nAbrir a página de download agora?"
            if ([Windows.MessageBox]::Show($msg, 'StivenLarp', 'YesNo', 'Warning') -eq 'Yes') { Start-Process $url }
            return
        }
        if (-not (Get-GameDir)) { Show-GameDir; return }
        $mode = Get-Mode; $mult = Get-Mult
        # ETAPA 27: o DLSS Frame Generation (MFG Super Motion e o nativo) exige o Agendamento de GPU do Windows
        if ($mode -in 'dlss', 'native') {
            # ETAPA 32: estado real pelo driver; o registro sozinho dava falso "desligado"
            $hags = Get-HagsState
            if ($hags -eq 'off') {
                $msg = "O ""Agendamento de GPU acelerado por hardware"" está desligado no Windows.`n`nSem ele a NVIDIA não liga o DLSS Frame Generation, e o MFG Super Motion não carrega.`n`nPara ligar: Configurações > Sistema > Vídeo > Gráficos, ative a opção e reinicie o PC.`n`nSim: abrir essas configurações agora.`nNão: jogar assim mesmo."
                if ([Windows.MessageBox]::Show($msg, 'StivenLarp', 'YesNo', 'Warning') -eq 'Yes') {
                    Start-Process 'ms-settings:display-advancedgraphics'
                    return
                }
            } elseif ($hags -eq 'reboot') {
                $msg = "O ""Agendamento de GPU acelerado por hardware"" está ligado nas configurações, mas o Windows só aplica depois de reiniciar o PC.`n`nAté reiniciar, a NVIDIA não liga o DLSS Frame Generation, e o MFG Super Motion não carrega.`n`nSim: jogar assim mesmo.`nNão: voltar (reinicie o PC e abra de novo)."
                if ([Windows.MessageBox]::Show($msg, 'StivenLarp', 'YesNo', 'Warning') -ne 'Yes') { return }
            }
        }
        $preset = if ($ui.PresetA.IsChecked) { 'A' } else { 'C' }
        $console = if ($ui.ConX.IsChecked) { 'X' } else { 'S' }

        $generator = if ($mode -eq 'native') { 'dlss' } else { $mode }
        Set-IniValue $settingsIni 'frame_generator' $generator ' = '
        Set-IniValue $settingsIni 'frame_generation' $mult ' = '
        if ($mode -eq 'dlss') { Set-IniValue $sm86Ini 'Preset' $preset '=' }
        @{ console = $console; mode = $mode; mult = $mult; preset = $preset } | ConvertTo-Json | Set-Content $stateFile -Encoding utf8

        $args_ = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$(Join-Path $bin 'launch.ps1')`"")
        if ($console -eq 'S') { $args_ += '-SeriesS' }
        $args_ += switch ($mode) { 'dlss' { '-Sm86' } 'native' { '-NativeFg' } default { '-Mvfg' } }
        Start-Process powershell -ArgumentList $args_ -WorkingDirectory $here -WindowStyle Minimized
        $win.Close()
    } catch { $ui.Status.Text = "Erro: $($_.Exception.Message)" }
})

$ui.BtnRestore.Add_Click({
    if (Test-GameOpen) { $ui.Status.Text = 'Feche o jogo antes de restaurar.'; return }
    $p = Join-Path $here 'padrao-stivenlarp'
    try {
        Copy-Item (Join-Path $p 'settings.ini') $settingsIni -Force
        Copy-Item (Join-Path $p 'launch.ps1') (Join-Path $bin 'launch.ps1') -Force
        Copy-Item (Join-Path $p 'larp.exe') (Join-Path $bin 'larp.exe') -Force
        Copy-Item (Join-Path $p 'options.ini') (Join-Path $here 'options.ini') -Force
        $ui.Status.Text = 'Padrão do StivenLarp restaurado.'
    } catch { $ui.Status.Text = "Erro ao restaurar: $($_.Exception.Message)" }
})

$ui.BtnFolder.Add_Click({ Start-Process explorer.exe $here })

# --- versao e aviso de versao nova (ETAPA 28) ---
$win.FindName('VerRun').Text = " v$appVersion"
function Test-Newer([string]$tag) { try { [version]($tag.Trim().TrimStart('v', 'V')) -gt [version]$appVersion } catch { $false } }
function Show-Update([string]$tag) {
    $ui.UpdateBox.Tag = "Nova versão $tag disponível!"

    $ui.UpdateBox.Visibility = 'Visible'
}
$ui.UpdateBox.Add_Click({ Start-Process $releasesUrl })
if ($env:STIVENLARP_LAUNCHER_FAKE_LATEST) {
    # so para teste: finge que esta e a ultima versao no GitHub
    if (Test-Newer $env:STIVENLARP_LAUNCHER_FAKE_LATEST) { Show-Update $env:STIVENLARP_LAUNCHER_FAKE_LATEST }
} elseif (-not $env:STIVENLARP_LAUNCHER_SNAPSHOT) {
    # pergunta ao GitHub a ultima Release sem travar a janela; sem internet, nao mostra nada
    $updPs = [powershell]::Create().AddScript({
        try {
            [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
            (Invoke-RestMethod 'https://api.github.com/repos/Stiven0101/StivenLarpVI/releases/latest' `
                -Headers @{ 'User-Agent' = 'StivenLarp-Launcher' } -TimeoutSec 8).tag_name
        } catch { $null }
    })
    $updAsync = $updPs.BeginInvoke()
    $updTimer = New-Object Windows.Threading.DispatcherTimer
    $updTimer.Interval = [TimeSpan]::FromMilliseconds(400)
    $updTimer.Add_Tick({
        if (-not $updAsync.IsCompleted) { return }
        $updTimer.Stop()
        try { $tag = @($updPs.EndInvoke($updAsync))[0]; if ($tag -and (Test-Newer "$tag")) { Show-Update "$tag" } } catch {}
        $updPs.Dispose()
    })
    $updTimer.Start()
}


if ($env:STIVENLARP_LAUNCHER_SNAPSHOT) {
    # so para conferir o visual: desenha a janela num PNG e sai, sem abrir nada
    $win.Show(); $win.UpdateLayout()
    $rtb = New-Object Windows.Media.Imaging.RenderTargetBitmap ([int]$win.ActualWidth), ([int]$win.ActualHeight), 96, 96, ([Windows.Media.PixelFormats]::Pbgra32)
    $rtb.Render($win)
    $enc = New-Object Windows.Media.Imaging.PngBitmapEncoder
    $enc.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($rtb))
    $fs = [IO.File]::Create($env:STIVENLARP_LAUNCHER_SNAPSHOT); $enc.Save($fs); $fs.Close()
    $win.Close(); return
}
$null = $win.ShowDialog()
