# Le crates\larp-game\src\settings.rs e settings\pt.rs do VODKA e escreve a tabela da pagina Graficos Avancados:
# uma linha por opcao: secao|chave|nome PT|valor1;valor2;...|descricao PT
param([string]$Repo, [string]$Out)
$rs = [IO.File]::ReadAllText("$Repo\crates\larp-game\src\settings.rs")
$pt = [IO.File]::ReadAllText("$Repo\crates\larp-hle\src\settings\pt.rs")
$consts = @{}
foreach ($m in [regex]::Matches($rs, '(?s)const ([A-Z_]+): &\[Choice\] = &\[(.*?)\];')) { $consts[$m.Groups[1].Value] = $m.Groups[2].Value }
function Get-Choices([string]$raw) {
    $raw = $raw.Trim()
    if ($consts.ContainsKey($raw)) { $raw = $consts[$raw] }
    ([regex]::Matches($raw, 'c\("([^"]+)"') | ForEach-Object { $_.Groups[1].Value }) -join ';'
}
function Get-Pt([string]$fn, [string]$key, [string]$en) {
    $start = $pt.IndexOf("pub(super) fn $fn("); $body = $pt.Substring($start)
    $m = [regex]::Match($body, '(?m)^\s*"' + [regex]::Escape($key) + '" => "([^"]*)"')
    if ($m.Success) { return $m.Groups[1].Value }
    if ($fn -eq 'about') {
        if ($key -like 'tex_lod_scale*') { return 'Escala da distância do detalhe das texturas deste grupo.' }
        if ($key -like '*_lod' -or $key -eq 'lod_scale') { return 'Escala da distância do detalhe.' }
        if ($key -like '*quality*' -or $key -in 'tessellation','alpha_transmission' -or $key -like 'hair_*') { return 'Qualidade deste efeito no jogo (baixo, médio, alto, ultra).' }
    }
    $en
}
$rows = New-Object System.Collections.Generic.List[string]
# as opcoes que a aba Jogar ja controla ficam fora (o JOGAR gravaria por cima)
$skip = 'frame_generation', 'frame_generator'
foreach ($m in [regex]::Matches($rs, '(?s)key: "(\w+)",\s*page: Page::(\w+),\s*label: "([^"]*)",\s*about: "((?:[^"\\]|\\.)*)",.*?choices: (&\[.*?\]|[A-Z_]+),\s*when:')) {
    $k = $m.Groups[1].Value; if ($k -in $skip) { continue }
    $sec = if ($m.Groups[2].Value -eq 'Picture') { 'picture' } else { 'untested' }
    $rows.Add(('{0}|{1}|{2}|{3}|{4}' -f $sec, $k, (Get-Pt 'label' $k $m.Groups[3].Value), (Get-Choices $m.Groups[5].Value), (Get-Pt 'about' $k $m.Groups[4].Value)))
}
foreach ($m in [regex]::Matches($rs, 'untested\("(\w+)", "([^"]*)", "([^"]*)", 0x[0-9a-fA-F]+, Kind::\w+, (&\[.*?\]|[A-Z_]+), When::\w+\)')) {
    $k = $m.Groups[1].Value
    $rows.Add(('untested|{0}|{1}|{2}|{3}' -f $k, (Get-Pt 'label' $k $m.Groups[2].Value), (Get-Choices $m.Groups[4].Value), (Get-Pt 'about' $k $m.Groups[3].Value)))
}
[IO.File]::WriteAllLines($Out, $rows, (New-Object Text.UTF8Encoding $false))
"$($rows.Count) opcoes"
