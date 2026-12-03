# Monta web/dist/ com o build WebAssembly e, opcionalmente, publica no GitHub Pages.
#
# Uso:
#   .\web\deploy.ps1           -> só monta web\dist\
#   .\web\deploy.ps1 -Push     -> monta e envia para a branch gh-pages do GitHub
param(
    [switch]$Push,
    [string]$Remote = "https://github.com/ArturRegadas/Ratatouille_SlotMachine.git"
)

$ErrorActionPreference = "Stop"

$here  = Split-Path -Parent $MyInvocation.MyCommand.Path
$build = Join-Path $here "build-wasm"
$dist  = Join-Path $here "dist"

if (-not (Test-Path (Join-Path $build "appRatatouilleWeb.wasm"))) {
    throw "Build WASM não encontrado em $build. Compile antes (veja o README)."
}

# Monta a pasta de publicação do zero.
if (Test-Path $dist) { Remove-Item $dist -Recurse -Force }
New-Item -ItemType Directory -Path $dist | Out-Null

Copy-Item (Join-Path $build "appRatatouilleWeb.*") $dist
Copy-Item (Join-Path $build "assets") $dist -Recurse

# O GitHub Pages abre index.html na raiz do site.
Copy-Item (Join-Path $dist "appRatatouilleWeb.html") (Join-Path $dist "index.html")

# Impede o Jekyll de ignorar arquivos que começam com "_".
New-Item -ItemType File -Path (Join-Path $dist ".nojekyll") | Out-Null

$sizeMb = [math]::Round(((Get-ChildItem $dist -Recurse -File | Measure-Object Length -Sum).Sum) / 1MB, 1)
Write-Host "dist pronto em $dist ($sizeMb MB)"

if ($Push) {
    # Repositório temporário só com o conteúdo do site. Não toca no repositório principal.
    Push-Location $dist
    try {
        git init -q -b gh-pages
        git add -A
        git commit -q -m "Deploy $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
        git push -f $Remote gh-pages:gh-pages
        if ($LASTEXITCODE -ne 0) { throw "git push falhou (código $LASTEXITCODE)." }
    }
    finally {
        Pop-Location
        Remove-Item (Join-Path $dist ".git") -Recurse -Force -ErrorAction SilentlyContinue
    }
    Write-Host "Publicado na branch gh-pages de $Remote"
}
else {
    Write-Host "Nada foi enviado. Para publicar, rode com -Push."
}
