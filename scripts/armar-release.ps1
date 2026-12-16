#Requires -Version 7.2
<#
.SYNOPSIS
    CTIA-3.1 · Arma una release del repo datawallet-connect-to-ia.

.DESCRIPTION
    Orden de trabajo (IMPLEMENTACION-CONNECT-TO-IA.md §83.5 a §83.8, §83.12):

      1. Lee manifiesto/manifiesto-base.json: UNICA fuente de los marcadores
         (desarrollador, soporte, privacidad) y de la version.
      2. Verifica, sin escribir nada:
           - marcadores pendientes (_marcadores): con -Etiqueta publica se niega;
             con privada avisa y sigue (P-3.2)
           - CHANGELOG.md con la entrada de la version
           - los JSON parsean; .mcp.json sin token ni URL escritos
           - frontmatter de las cinco skills (name = carpeta, description sin
             ": " fuera de comillas, R7-01 / P-3.31)
           - GEMINI.md sin {{...}} sin reemplazar
           - nada de stock_alertas ni inventario_serie (A27, P-3.28)
           - ningun token dwai_, URL de cliente real, lab.dataoil.com.ar ni
             client_secret con valor (P-3.29)
      3. Copia marcadores y version a marketplace.json, plugin.json y
         gemini-extension.json (en este solo la version: su manifiesto no tiene
         campos de autor ni de contacto). Reescribe un archivo solo si algun
         valor cambia.
      4. Espeja plugins/datawallet/skills en gemini-extension/skills.
      5. Genera en dist/<version>/:
           datawallet-plugin-<v>.zip             carpeta datawallet/ con .claude-plugin/plugin.json
                                                 (claude.ai Team/Enterprise y Pro/Max "Upload plugin")
           datawallet-gemini-extension-<v>.zip   gemini-extension.json en la RAIZ
                                                 (gemini extensions install <carpeta descomprimida>)
           skill-<nombre>-<v>.zip  x5            <nombre>/SKILL.md en el primer nivel
           SHA256SUMS.txt

    No hace commit, ni push, ni crea la release en GitHub: imprime los pasos.
    La rama por defecto del repo es solo lo liberado (§83.6.2): claude.ai
    sincroniza los plugins de organizacion desde esa rama en cada push.

.PARAMETER Etiqueta
    privada (default) o publica. Una release publica exige manifiesto sin
    marcadores pendientes y CHANGELOG con la version.

.PARAMETER SoloVerificar
    Hace las verificaciones del paso 2 y termina, sin escribir nada.

.EXAMPLE
    pwsh -ExecutionPolicy Bypass -File scripts/armar-release.ps1

.EXAMPLE
    pwsh -ExecutionPolicy Bypass -File scripts/armar-release.ps1 -SoloVerificar

.EXAMPLE
    pwsh -ExecutionPolicy Bypass -File scripts/armar-release.ps1 -Etiqueta publica

.NOTES
    Requiere PowerShell 7.2 o superior (winget install Microsoft.PowerShell).
    Windows PowerShell 5.1 no sirve: su ConvertTo-Json reformatea y escapa
    los JSON del repo, y su Compress-Archive escribe rutas con "\" que los
    importadores de ZIP no reconocen.
    Codigo de salida: 0 ok · 1 verificacion fallida · 2 error inesperado.
#>
[CmdletBinding()]
param(
    [ValidateSet('privada', 'publica')]
    [string] $Etiqueta = 'privada',

    [switch] $SoloVerificar
)

Set-StrictMode -Version 3.0
$ErrorActionPreference = 'Stop'

# ─────────────────────────────────────────────────────────────────────────
# Constantes del repo (§83.5)
# ─────────────────────────────────────────────────────────────────────────
$Raiz          = Split-Path -Parent $PSScriptRoot
$RutaManif     = Join-Path $Raiz 'manifiesto/manifiesto-base.json'
$RutaMarket    = Join-Path $Raiz '.claude-plugin/marketplace.json'
$RutaPlugin    = Join-Path $Raiz 'plugins/datawallet'
$RutaPluginJs  = Join-Path $RutaPlugin '.claude-plugin/plugin.json'
$RutaMcpJs     = Join-Path $RutaPlugin '.mcp.json'
$RutaSkills    = Join-Path $RutaPlugin 'skills'
$RutaGemini    = Join-Path $Raiz 'gemini-extension'
$RutaGeminiJs  = Join-Path $RutaGemini 'gemini-extension.json'
$RutaGeminiMd  = Join-Path $RutaGemini 'GEMINI.md'
$RutaGemSkills = Join-Path $RutaGemini 'skills'
$RutaChangelog = Join-Path $Raiz 'CHANGELOG.md'
$NombrePlugin  = 'datawallet'

# Las cinco skills de §83.10. Una skill nueva se agrega aca en el mismo cambio
# (version minor, §83.6.3).
$SkillsEsperadas = @(
    'terminologia-local'
    'analisis-ventas-estacion'
    'diagnostico-datos'
    'revision-cierre-turno'
    'control-stock'
)

# Lo que el escaneo de texto no mira: este script (nombra los patrones),
# lo generado y lo que no es del repo.
$CarpetasExcluidas = @('.git', 'dist', 'scripts', 'node_modules', '.venv', '__pycache__')
$ExtensionesTexto  = @('.md', '.json', '.py', '.ts', '.txt', '.yml', '.yaml', '.toml')
$ArchivosBasura    = @('Thumbs.db', 'desktop.ini', '.DS_Store')

$Utf8SinBom = [System.Text.UTF8Encoding]::new($false)
$Errores    = [System.Collections.Generic.List[string]]::new()
$Avisos     = [System.Collections.Generic.List[string]]::new()

# ─────────────────────────────────────────────────────────────────────────
# Utilidades
# ─────────────────────────────────────────────────────────────────────────
function Rel([string] $Ruta) {
    [System.IO.Path]::GetRelativePath($Raiz, $Ruta).Replace('\', '/')
}

function Error-Release([string] $Texto) { $Errores.Add($Texto) }
function Aviso-Release([string] $Texto) { $Avisos.Add($Texto) }

function Leer-Json([string] $Ruta) {
    if (-not (Test-Path -LiteralPath $Ruta -PathType Leaf)) {
        Error-Release "No existe $(Rel $Ruta)."
        return $null
    }
    try {
        return (Get-Content -LiteralPath $Ruta -Raw -Encoding utf8 | ConvertFrom-Json -Depth 64)
    }
    catch {
        Error-Release "JSON invalido en $(Rel $Ruta): $($_.Exception.Message)"
        return $null
    }
}

function Escribir-Json($Objeto, [string] $Ruta) {
    $texto = ($Objeto | ConvertTo-Json -Depth 64).Replace("`r`n", "`n") + "`n"
    [System.IO.File]::WriteAllText($Ruta, $texto, $Utf8SinBom)
}

function Tiene([object] $Objeto, [string] $Propiedad) {
    $null -ne $Objeto -and $null -ne $Objeto.PSObject.Properties[$Propiedad]
}

# Lee una propiedad de un JSON sin romper con StrictMode si no existe.
function Valor([object] $Objeto, [string] $Propiedad) {
    if (Tiene $Objeto $Propiedad) { return $Objeto.PSObject.Properties[$Propiedad].Value }
    return $null
}

# Fija $Objeto.$Propiedad = $Valor. Devuelve $true si cambio algo.
function Fijar([object] $Objeto, [string] $Propiedad, [object] $Valor) {
    $p = $Objeto.PSObject.Properties[$Propiedad]
    if ($null -eq $p) {
        $Objeto | Add-Member -NotePropertyName $Propiedad -NotePropertyValue $Valor
        return $true
    }
    if ($p.Value -ceq $Valor) { return $false }
    $p.Value = $Valor
    return $true
}

function Asegurar-Objeto([object] $Objeto, [string] $Propiedad) {
    if ((Valor $Objeto $Propiedad) -isnot [System.Management.Automation.PSCustomObject]) {
        $Objeto | Add-Member -NotePropertyName $Propiedad -NotePropertyValue ([pscustomobject]@{}) -Force
    }
    $Objeto.$Propiedad
}

function Archivos-Del-Arbol([string] $Carpeta) {
    Get-ChildItem -LiteralPath $Carpeta -Recurse -File -Force |
        Where-Object { $ArchivosBasura -notcontains $_.Name } |
        Sort-Object FullName
}

# ZIP con rutas "/" (las de Windows PowerShell 5.1 salen con "\").
function Nuevo-Zip([string] $Destino, [string] $Origen, [string] $Prefijo) {
    $fs = [System.IO.File]::Open($Destino, [System.IO.FileMode]::CreateNew)
    try {
        $zip = [System.IO.Compression.ZipArchive]::new($fs, [System.IO.Compression.ZipArchiveMode]::Create)
        try {
            foreach ($f in (Archivos-Del-Arbol $Origen)) {
                $rel = [System.IO.Path]::GetRelativePath($Origen, $f.FullName).Replace('\', '/')
                $null = [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
                    $zip, $f.FullName, "$Prefijo$rel", [System.IO.Compression.CompressionLevel]::Optimal)
            }
        }
        finally { $zip.Dispose() }
    }
    finally { $fs.Dispose() }
}

# Frontmatter YAML minimo de un SKILL.md: "clave: valor" en el primer nivel.
function Leer-Frontmatter([string] $Ruta) {
    $lineas = [System.IO.File]::ReadAllLines($Ruta, $Utf8SinBom)
    if ($lineas.Count -eq 0 -or $lineas[0].TrimStart([char]0xFEFF).Trim() -ne '---') { return $null }
    $fm = [ordered]@{}
    for ($i = 1; $i -lt $lineas.Count; $i++) {
        $l = $lineas[$i]
        if ($l.Trim() -eq '---') { return $fm }
        if ($l -match '^([A-Za-z0-9_-]+):\s?(.*)$') { $fm[$Matches[1]] = $Matches[2].Trim() }
    }
    return $null   # sin cierre
}

function Sin-Comillas([string] $Valor) {
    if ($Valor.Length -ge 2 -and (($Valor[0] -eq '"' -and $Valor[-1] -eq '"') -or ($Valor[0] -eq "'" -and $Valor[-1] -eq "'"))) {
        return $Valor.Substring(1, $Valor.Length - 2)
    }
    $Valor
}

try {
    Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem

    Write-Host ''
    Write-Host "datawallet-connect-to-ia · armar-release · etiqueta: $Etiqueta" -ForegroundColor Cyan
    Write-Host "Repo: $Raiz"
    Write-Host ''

    # ─────────────────────────────────────────────────────────────────────
    # 1. Manifiesto base
    # ─────────────────────────────────────────────────────────────────────
    $manif = Leer-Json $RutaManif
    $version = $null
    if ($null -ne $manif) {
        foreach ($campo in 'nombre', 'nombre_corto', 'desarrollador', 'privacidad', 'soporte', 'version') {
            if (-not (Tiene $manif $campo) -or [string]::IsNullOrWhiteSpace([string]$manif.$campo)) {
                Error-Release "manifiesto-base.json: falta '$campo'."
            }
        }
        if ((Tiene $manif 'nombre_corto') -and $manif.nombre_corto -ne $NombrePlugin) {
            Error-Release "manifiesto-base.json: nombre_corto es '$($manif.nombre_corto)'; el plugin y la extension se llaman '$NombrePlugin'."
        }
        if (Tiene $manif 'version') {
            $version = [string]$manif.version
            if ($version -notmatch '^\d+\.\d+\.\d+$') {
                Error-Release "manifiesto-base.json: version '$version' no es x.y.z (§83.6.3)."
                $version = $null
            }
        }
        if ((Tiene $manif 'soporte') -and [string]$manif.soporte -notmatch '^[^@\s]+@[^@\s]+\.[^@\s]+$') {
            Error-Release "manifiesto-base.json: soporte '$($manif.soporte)' no es un correo."
        }
        if ((Tiene $manif 'privacidad') -and [string]$manif.privacidad -notmatch '^https://') {
            Error-Release "manifiesto-base.json: privacidad tiene que ser una URL https://."
        }

        # Marcadores (A34, P-3.2)
        $pendientes = @()
        if (Tiene $manif '_marcadores') { $pendientes = @($manif._marcadores) }
        if ($pendientes.Count -gt 0) {
            $lista = $pendientes -join ', '
            if ($Etiqueta -eq 'publica') {
                Error-Release "Marcadores pendientes en manifiesto-base.json (_marcadores: $lista). Una release publica no sale con marcadores (A34)."
            }
            else {
                Aviso-Release "Marcadores pendientes: $lista. Se acepta en una release privada; antes de publicar, completarlos y vaciar _marcadores (A34)."
            }
        }
    }

    # ─────────────────────────────────────────────────────────────────────
    # 2. Verificaciones
    # ─────────────────────────────────────────────────────────────────────

    # 2.1 CHANGELOG
    if ($null -ne $version) {
        if (-not (Test-Path -LiteralPath $RutaChangelog -PathType Leaf)) {
            Error-Release 'No existe CHANGELOG.md.'
        }
        else {
            $cl = Get-Content -LiteralPath $RutaChangelog -Raw -Encoding utf8
            $patron = '(?m)^#{1,3}\s*\[?v?' + [regex]::Escape($version) + '\]?(\s|$)'
            if ($cl -notmatch $patron) {
                $t = "CHANGELOG.md no tiene una entrada '## [$version]'. Si la version es minor, la entrada dice la version minima del puente (§83.6.3)."
                if ($Etiqueta -eq 'publica') { Error-Release $t } else { Aviso-Release $t }
            }
        }
    }

    # 2.2 JSON
    $market  = Leer-Json $RutaMarket
    $plugin  = Leer-Json $RutaPluginJs
    $mcp     = Leer-Json $RutaMcpJs
    $gemini  = Leer-Json $RutaGeminiJs

    if ($null -ne $market) {
        $entrada = @(Valor $market 'plugins') | Where-Object { (Valor $_ 'name') -eq $NombrePlugin } | Select-Object -First 1
        if ($null -eq $entrada) {
            Error-Release "marketplace.json: no hay una entrada '$NombrePlugin' en plugins."
        }
        elseif ((Valor $entrada 'source') -ne "./plugins/$NombrePlugin") {
            Error-Release "marketplace.json: la entrada '$NombrePlugin' apunta a '$(Valor $entrada 'source')'; tiene que ser './plugins/$NombrePlugin'."
        }
    }
    if ($null -ne $plugin -and (Valor $plugin 'name') -ne $NombrePlugin) {
        Error-Release "plugin.json: name es '$(Valor $plugin 'name')'; tiene que ser '$NombrePlugin'."
    }
    if ($null -ne $gemini -and (Valor $gemini 'name') -ne $NombrePlugin) {
        Error-Release "gemini-extension.json: name es '$(Valor $gemini 'name')'; tiene que ser '$NombrePlugin'."
    }

    # .mcp.json: URL y token salen de userConfig, nunca escritos (§83.8.2)
    if ($null -ne $mcp) {
        $srv = Valor (Valor $mcp 'mcpServers') $NombrePlugin
        if ($null -eq $srv) {
            Error-Release ".mcp.json: falta mcpServers.$NombrePlugin."
        }
        else {
            if ([string](Valor $srv 'url') -ne '${user_config.url_puente}') {
                Error-Release ".mcp.json: url tiene que ser `${user_config.url_puente}`, no una URL escrita."
            }
            $auth = [string](Valor (Valor $srv 'headers') 'Authorization')
            if ($auth -ne 'Bearer ${user_config.token}') {
                Error-Release ".mcp.json: headers.Authorization tiene que ser 'Bearer `${user_config.token}'."
            }
        }
    }

    # 2.3 Skills
    if (-not (Test-Path -LiteralPath $RutaSkills -PathType Container)) {
        Error-Release "No existe $(Rel $RutaSkills)."
    }
    else {
        $presentes = @(Get-ChildItem -LiteralPath $RutaSkills -Directory -Force | ForEach-Object Name)
        foreach ($extra in ($presentes | Where-Object { $SkillsEsperadas -notcontains $_ })) {
            Aviso-Release "Skill no listada en el script: skills/$extra. Si es nueva, sumarla a `$SkillsEsperadas (y subir la version minor)."
        }
        foreach ($nombre in $SkillsEsperadas) {
            $md = Join-Path $RutaSkills "$nombre/SKILL.md"
            if (-not (Test-Path -LiteralPath $md -PathType Leaf)) {
                Error-Release "Falta skills/$nombre/SKILL.md."
                continue
            }
            $fm = Leer-Frontmatter $md
            if ($null -eq $fm) {
                Error-Release "skills/$nombre/SKILL.md: sin frontmatter YAML (--- al principio y al final)."
                continue
            }
            $n = if ($fm.Contains('name')) { Sin-Comillas $fm['name'] } else { '' }
            if ($n -ne $nombre) {
                Error-Release "skills/$nombre/SKILL.md: name es '$n'; tiene que ser igual a la carpeta."
            }
            if (-not $fm.Contains('description') -or [string]::IsNullOrWhiteSpace($fm['description'])) {
                Error-Release "skills/$nombre/SKILL.md: falta description."
            }
            else {
                $d = $fm['description']
                $bloque = $d -match '^[>|][+-]?$'
                $entreComillas = ($d.StartsWith('"') -and $d.EndsWith('"')) -or ($d.StartsWith("'") -and $d.EndsWith("'"))
                if (-not $bloque -and -not $entreComillas -and $d.Contains(': ')) {
                    Error-Release "skills/$nombre/SKILL.md: description tiene ': ' sin comillas; YAML lo lee como otra clave (R7-01). Ponerla entre comillas."
                }
                if (-not $bloque -and (Sin-Comillas $d).Length -gt 1024) {
                    Error-Release "skills/$nombre/SKILL.md: description pasa de 1024 caracteres."
                }
            }
        }
    }

    # 2.4 GEMINI.md
    if (-not (Test-Path -LiteralPath $RutaGeminiMd -PathType Leaf)) {
        Error-Release "No existe $(Rel $RutaGeminiMd)."
    }
    elseif ((Get-Content -LiteralPath $RutaGeminiMd -Raw -Encoding utf8) -match '\{\{[^}]+\}\}') {
        Error-Release "GEMINI.md tiene '$($Matches[0])' sin reemplazar (§83.12: la etiqueta va como 'la que devuelve contexto_estacion')."
    }

    # 2.5 Escaneo de texto (A27/P-3.28, P-3.29)
    $reglas = @(
        @{ Patron = 'stock_alertas|inventario_serie';                      Texto = 'herramienta fuera de la entrega (A27, P-3.28)' }
        @{ Patron = 'dwai_[0-9]';                                          Texto = 'parece un token dwai_ real (P-3.29)' }
        @{ Patron = '(?<![<\w-])[a-z0-9-]+\.ia\.dataoil\.com\.ar';         Texto = 'URL de un cliente real; usar <cliente>.ia.dataoil.com.ar (P-3.29)' }
        @{ Patron = 'lab\.dataoil\.com\.ar';                               Texto = 'servidor de laboratorio de DataOil (R5-01)' }
        @{ Patron = '"client_secret"\s*:\s*"[^"]+"';                       Texto = 'client_secret con valor (P-3.29)' }
    )
    $textos = Get-ChildItem -LiteralPath $Raiz -Recurse -File -Force | Where-Object {
        $rel = Rel $_.FullName
        $ExtensionesTexto -contains $_.Extension.ToLowerInvariant() -and
            -not ($CarpetasExcluidas | Where-Object { $rel -eq $_ -or $rel.StartsWith("$_/") -or $rel.Contains("/$_/") })
    }
    foreach ($archivo in $textos) {
        $n = 0
        foreach ($linea in [System.IO.File]::ReadLines($archivo.FullName, $Utf8SinBom)) {
            $n++
            foreach ($r in $reglas) {
                if ($linea -match $r.Patron) {
                    Error-Release "$(Rel $archivo.FullName):$n · $($r.Texto): '$($Matches[0])'"
                }
            }
        }
    }

    # ─────────────────────────────────────────────────────────────────────
    # Resultado de las verificaciones
    # ─────────────────────────────────────────────────────────────────────
    foreach ($a in $Avisos) { Write-Host "  AVISO  $a" -ForegroundColor Yellow }
    if ($Errores.Count -gt 0) {
        foreach ($e in $Errores) { Write-Host "  ERROR  $e" -ForegroundColor Red }
        Write-Host ''
        Write-Host "No se genera la release: $($Errores.Count) error(es)." -ForegroundColor Red
        exit 1
    }
    Write-Host "  OK     verificaciones ($($SkillsEsperadas.Count) skills, $(@($textos).Count) archivos de texto escaneados)" -ForegroundColor Green

    if ($SoloVerificar) {
        Write-Host ''
        Write-Host '-SoloVerificar: no se escribio nada.'
        exit 0
    }

    # ─────────────────────────────────────────────────────────────────────
    # 3. Marcadores y version a los tres manifiestos
    # ─────────────────────────────────────────────────────────────────────
    $cambiados = [System.Collections.Generic.List[string]]::new()

    # marketplace.json · owner; la version NO va en la entrada (§83.6.2)
    $c = $false
    $owner = Asegurar-Objeto $market 'owner'
    $c = (Fijar $owner 'name'  ([string]$manif.desarrollador)) -or $c
    $c = (Fijar $owner 'email' ([string]$manif.soporte)) -or $c
    foreach ($p in @(Valor $market 'plugins')) {
        if ((Valor $p 'name') -eq $NombrePlugin -and (Tiene $p 'version')) {
            $p.PSObject.Properties.Remove('version')
            $c = $true
            Write-Host "  AVISO  marketplace.json: se quito 'version' de la entrada (va solo en plugin.json, §83.6.2)." -ForegroundColor Yellow
        }
    }
    if ($c) { Escribir-Json $market $RutaMarket; $cambiados.Add((Rel $RutaMarket)) }

    # plugin.json · version, author, homepage
    $c = $false
    $c = (Fijar $plugin 'version' $version) -or $c
    $author = Asegurar-Objeto $plugin 'author'
    $c = (Fijar $author 'name'  ([string]$manif.desarrollador)) -or $c
    $c = (Fijar $author 'email' ([string]$manif.soporte)) -or $c
    $c = (Fijar $plugin 'homepage' ([string]$manif.privacidad)) -or $c
    if ($c) { Escribir-Json $plugin $RutaPluginJs; $cambiados.Add((Rel $RutaPluginJs)) }

    # gemini-extension.json · solo version
    if (Fijar $gemini 'version' $version) {
        Escribir-Json $gemini $RutaGeminiJs
        $cambiados.Add((Rel $RutaGeminiJs))
    }

    # ─────────────────────────────────────────────────────────────────────
    # 4. Skills espejadas en la extension de Gemini
    # ─────────────────────────────────────────────────────────────────────
    if (Test-Path -LiteralPath $RutaGemSkills) { Remove-Item -LiteralPath $RutaGemSkills -Recurse -Force }
    $null = New-Item -ItemType Directory -Path $RutaGemSkills
    foreach ($nombre in (Get-ChildItem -LiteralPath $RutaSkills -Directory -Force | ForEach-Object Name)) {
        Copy-Item -LiteralPath (Join-Path $RutaSkills $nombre) -Destination $RutaGemSkills -Recurse -Force
    }
    Write-Host "  OK     skills copiadas a $(Rel $RutaGemSkills)" -ForegroundColor Green

    # ─────────────────────────────────────────────────────────────────────
    # 5. ZIP
    # ─────────────────────────────────────────────────────────────────────
    $dist = Join-Path $Raiz "dist/$version"
    if (Test-Path -LiteralPath $dist) { Remove-Item -LiteralPath $dist -Recurse -Force }
    $null = New-Item -ItemType Directory -Path $dist -Force

    $zips = [System.Collections.Generic.List[string]]::new()

    $z = Join-Path $dist "datawallet-plugin-$version.zip"
    Nuevo-Zip $z $RutaPlugin "$NombrePlugin/"
    $zips.Add($z)

    $z = Join-Path $dist "datawallet-gemini-extension-$version.zip"
    Nuevo-Zip $z $RutaGemini ''
    $zips.Add($z)

    foreach ($nombre in $SkillsEsperadas) {
        $z = Join-Path $dist "skill-$nombre-$version.zip"
        Nuevo-Zip $z (Join-Path $RutaSkills $nombre) "$nombre/"
        $zips.Add($z)
    }

    $sumas = foreach ($z in $zips) {
        '{0}  {1}' -f (Get-FileHash -LiteralPath $z -Algorithm SHA256).Hash.ToLowerInvariant(), (Split-Path -Leaf $z)
    }
    [System.IO.File]::WriteAllText((Join-Path $dist 'SHA256SUMS.txt'), (($sumas -join "`n") + "`n"), $Utf8SinBom)

    # ─────────────────────────────────────────────────────────────────────
    # Resumen y pasos siguientes
    # ─────────────────────────────────────────────────────────────────────
    Write-Host ''
    Write-Host "Release $version ($Etiqueta) en $(Rel $dist):" -ForegroundColor Cyan
    foreach ($z in $zips) {
        Write-Host ('  {0,-48} {1,8:N0} bytes' -f (Split-Path -Leaf $z), (Get-Item -LiteralPath $z).Length)
    }
    Write-Host '  SHA256SUMS.txt'
    Write-Host ''
    if ($cambiados.Count -gt 0) {
        Write-Host 'Manifiestos actualizados desde manifiesto-base.json:' -ForegroundColor Cyan
        foreach ($r in $cambiados) { Write-Host "  $r" }
    }
    else {
        Write-Host 'Manifiestos: sin cambios (ya coincidian con manifiesto-base.json).'
    }

    $rama = $null
    $ramaDefecto = $null
    if (Get-Command git -ErrorAction SilentlyContinue) {
        try {
            $rama = (& git -C $Raiz rev-parse --abbrev-ref HEAD 2>$null)
            $ref  = (& git -C $Raiz symbolic-ref --quiet refs/remotes/origin/HEAD 2>$null)
            if ($ref) { $ramaDefecto = $ref -replace '^refs/remotes/origin/', '' }
        }
        catch { }
    }
    if ($rama -and $ramaDefecto -and $rama -eq $ramaDefecto) {
        Write-Host ''
        Write-Host "  AVISO  Estas en la rama por defecto ($rama). Lo que se pushee aca llega a las organizaciones de claude.ai que sincronizan el plugin (§83.6.2)." -ForegroundColor Yellow
    }

    $destino = if ($ramaDefecto) { $ramaDefecto } else { '<rama por defecto>' }
    Write-Host ''
    Write-Host 'Pasos siguientes (el script no los hace):' -ForegroundColor Cyan
    Write-Host '  1. Revisar y commitear los cambios (git status) en la rama de trabajo. dist/ no se commitea.'
    Write-Host "  2. Fusionar a '$destino' SOLO al publicar: claude.ai sincroniza esa rama en cada push."
    Write-Host "  3. git tag v$version  y  git push origin v$version"
    Write-Host "  4. gh release create v$version dist/$version/*.zip dist/$version/SHA256SUMS.txt --title `"$version`" --notes-file <notas>"
    Write-Host '  5. Clientes sin GitHub: plugin -> Organization settings (Team/Enterprise) o Customize > Plugins > Add > Upload plugin (Pro/Max);'
    Write-Host '     extension -> descomprimir y "gemini extensions install <carpeta>"; skills sueltas -> un ZIP por skill.'
    Write-Host ''
    exit 0
}
catch {
    Write-Host ''
    Write-Host "Error inesperado: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host $_.ScriptStackTrace
    exit 2
}
