# Depth Browser - baixa, confere e instala a versao mais recente.
#
# Uso:
#   irm https://raw.githubusercontent.com/euvizinnho/depth-browser-releases/main/scripts/install.ps1 | iex
#
# Sem acento e sem caractere especial de proposito: o script roda via "iex"
# a partir de texto baixado pela rede, e a deteccao de codificacao nesse
# caminho nem sempre acerta UTF-8 no PowerShell 5.1 (o que vem no Windows por
# padrao) — um "->", "ç" ou aspas curvas quebram o parser em alguns locales.
#
# O que faz, nesta ordem: pergunta ao GitHub qual e a release mais recente,
# baixa o instalador para a pasta temporaria, confere o hash SHA-512 contra o
# que o build publicou (latest.yml) e so entao abre o instalador. Se o hash
# nao bater, o arquivo e apagado e nada e executado.

$ErrorActionPreference = 'Stop'
$repo = 'euvizinnho/depth-browser-releases'

Write-Host ''
Write-Host '  Depth Browser - instalador' -ForegroundColor Cyan
Write-Host ''

Write-Host 'Consultando a versao mais recente...'
$release = Invoke-RestMethod "https://api.github.com/repos/$repo/releases/latest" -Headers @{ 'User-Agent' = 'depth-browser-installer' }

$asset = $release.assets | Where-Object { $_.name -like '*.exe' } | Select-Object -First 1
if (-not $asset) {
    throw "Nao encontrei o instalador na release $($release.tag_name)."
}

$ymlAsset = $release.assets | Where-Object { $_.name -eq 'latest.yml' } | Select-Object -First 1

Write-Host ("Versao: {0}  ({1} MB)" -f $release.tag_name, [math]::Round($asset.size / 1MB))
Write-Host "Baixando $($asset.name)..."

$destino = Join-Path $env:TEMP $asset.name
Invoke-WebRequest $asset.browser_download_url -OutFile $destino

if ($ymlAsset) {
    Write-Host 'Conferindo integridade (SHA-512)...'

    # O GitHub serve o latest.yml como application/octet-stream, entao o
    # PowerShell 5.1 devolve bytes em vez de texto - sem isto a regex abaixo
    # nunca batia, e o script achava que nao tinha hash nenhum para conferir.
    $ymlResposta = Invoke-WebRequest $ymlAsset.browser_download_url -UseBasicParsing
    if ($ymlResposta.Content -is [byte[]]) {
        $ymlTexto = [System.Text.Encoding]::UTF8.GetString($ymlResposta.Content)
    } else {
        $ymlTexto = $ymlResposta.Content
    }

    # O primeiro "sha512:" no topo do arquivo, sem recuo - o de dentro de
    # "files:" e o mesmo valor, so que indentado.
    if ($ymlTexto -match '(?m)^sha512:\s*(\S+)') {
        $esperado = $Matches[1]
        $bytes = [System.IO.File]::ReadAllBytes($destino)
        $real = [Convert]::ToBase64String([System.Security.Cryptography.SHA512]::Create().ComputeHash($bytes))

        if ($real -ne $esperado) {
            Remove-Item $destino -Force
            throw 'O hash nao bateu com o publicado. O arquivo baixado foi apagado por seguranca - tente de novo, e se persistir, avise nas Issues.'
        }
        Write-Host 'OK - o arquivo e exatamente o que o build gerou.' -ForegroundColor Green
    } else {
        Write-Host 'Aviso: nao consegui ler o hash do latest.yml para conferir. Prosseguindo mesmo assim.' -ForegroundColor Yellow
    }
} else {
    Write-Host 'Aviso: esta release nao tem latest.yml. Prosseguindo sem conferencia de hash.' -ForegroundColor Yellow
}

Write-Host 'Abrindo o instalador - o SmartScreen deve avisar que o app nao tem assinatura digital (ver README); clique em "Mais informacoes" e depois em "Executar assim mesmo".'
Start-Process $destino
