# Depth Browser — downloads

![Última versão](https://img.shields.io/github/v/release/euvizinnho/depth-browser-releases?label=vers%C3%A3o&color=5a91fb)
![Downloads](https://img.shields.io/github/downloads/euvizinnho/depth-browser-releases/total?label=downloads&color=5a91fb)
![Windows](https://img.shields.io/badge/Windows-10%20%2F%2011-0078d4)

Instaladores do **Depth Browser** e os metadados que o atualizador automático
consulta (`latest.yml` e equivalentes).

Este repositório **não contém código-fonte** — ele existe apenas para que os
apps já instalados consigam baixar as atualizações sem precisar de um token,
e para que qualquer pessoa consiga baixar o instalador sem uma conta no
GitHub. [Site oficial](https://www.depthbrowser.site) · [Ajuda](https://www.depthbrowser.site/ajuda)

## Índice

- [Baixar](#baixar)
- [Instalar por comando (PowerShell)](#instalar-por-comando-powershell)
- [Baixar por comando, sem instalar](#baixar-por-comando-sem-instalar)
- ["O Windows protegeu o computador"](#o-windows-protegeu-o-computador)
- [Como conferir que o arquivo é o mesmo que foi publicado](#como-conferir-que-o-arquivo-é-o-mesmo-que-foi-publicado)
- [Atualizações](#atualizações)
- [Desinstalar](#desinstalar)
- [Perguntas frequentes](#perguntas-frequentes)

## Baixar

Pegue a versão mais recente em **[Releases](../../releases/latest)**.

| Sistema | Arquivo |
| --- | --- |
| Windows 10 / 11 (64 bits) | `Depth-Browser-Setup-<versão>.exe` |

macOS e Linux ainda não têm build — acompanhe as [Releases](../../releases)
para quando saírem.

## Instalar por comando (PowerShell)

Baixa a versão mais recente, confere o hash contra o que o build publicou e
abre o instalador — sem precisar visitar a página de releases:

```powershell
irm https://raw.githubusercontent.com/euvizinnho/depth-browser-releases/main/scripts/install.ps1 | iex
```

`irm` e `iex` são apelidos do PowerShell para `Invoke-RestMethod` e
`Invoke-Expression`; já vêm prontos em qualquer Windows 10/11. Prefere ler o
script antes de rodar? Ele está em [`scripts/install.ps1`](scripts/install.ps1) —
é só isso que o comando acima baixa e executa, nada além disso.

Rodando pelo **Prompt de Comando (cmd)** em vez do PowerShell, chame o
PowerShell a partir dele:

```cmd
powershell -Command "irm https://raw.githubusercontent.com/euvizinnho/depth-browser-releases/main/scripts/install.ps1 | iex"
```

## Baixar por comando, sem instalar

Só o arquivo, sem abrir o instalador nem conferir hash — útil em scripts
próprios:

```powershell
$release = irm https://api.github.com/repos/euvizinnho/depth-browser-releases/releases/latest
$asset = $release.assets | Where-Object { $_.name -like '*.exe' }
irm $asset.browser_download_url -OutFile $asset.name
```

Sabendo já o número da versão, dá pra baixar direto com `curl` (disponível
por padrão desde o Windows 10 versão 1803):

```cmd
curl -L -o Depth-Browser-Setup.exe "https://github.com/euvizinnho/depth-browser-releases/releases/download/v1.3.1/Depth-Browser-Setup-1.3.1.exe"
```

Troque `v1.3.1` pela versão que quer — a URL muda a cada release, então esse
comando fica desatualizado; para sempre pegar a mais recente sem descobrir o
número à mão, use o script do PowerShell acima.

## "O Windows protegeu o computador"

Ao abrir o instalador, o **SmartScreen** vai exibir esse aviso:

> O Microsoft Defender SmartScreen impediu que um aplicativo não reconhecido
> fosse iniciado.

Isso acontece porque o instalador **não tem assinatura digital** — um
certificado de código custa a partir de ~US$ 10/mês e ainda não foi adquirido
para este projeto. O aviso é sobre a *ausência de certificado*, não sobre o
conteúdo do arquivo.

Para instalar mesmo assim:

1. Clique em **Mais informações**
2. Clique em **Executar assim mesmo**

## Como conferir que o arquivo é o mesmo que foi publicado

Cada release traz um `latest.yml` com o hash SHA-512 do instalador. Se você
instalou pelo [script do PowerShell](#instalar-por-comando-powershell), essa
conferência já foi feita automaticamente. Para checar à mão um arquivo que
você já baixou:

```powershell
$bytes = [System.IO.File]::ReadAllBytes("Depth-Browser-Setup-1.3.1.exe")
[Convert]::ToBase64String([System.Security.Cryptography.SHA512]::Create().ComputeHash($bytes))
```

O resultado deve ser idêntico ao campo `sha512` do `latest.yml` da mesma
release ([exemplo](../../releases/latest/download/latest.yml)). Batendo, o
arquivo é exatamente o que o build gerou.

## Atualizações

Depois de instalado, o Depth se atualiza sozinho: verifica ao abrir e a cada
3 horas, baixa em segundo plano e avisa quando estiver pronto.

O download é **incremental** — compara a versão instalada com a nova e busca
só os trechos que mudaram, em vez do instalador inteiro.

## Desinstalar

Como qualquer programa do Windows: **Configurações → Aplicativos → Aplicativos
instalados → Depth Browser → Desinstalar**. O instalador não deixa nenhum
processo em segundo plano nem se registra para abrir sozinho — desinstalar
remove tudo.

## Perguntas frequentes

**Por que não está na Microsoft Store?**
Publicar lá exige um cadastro de desenvolvedor pago e uma revisão por
aplicativo. Nada descarta o futuro, mas por ora a distribuição é direta.

**O instalador é seguro mesmo sem assinatura?**
O arquivo é público e o hash de cada release é publicado junto (ver
[verificação](#como-conferir-que-o-arquivo-é-o-mesmo-que-foi-publicado)) — o
que falta é só o *selo* de um certificado pago, não uma checagem de
conteúdo. Quem preferir, pode conferir o hash antes de instalar.

**Por que este repositório não tem o código-fonte?**
O código do Depth Browser fica em um repositório privado. Este aqui existe
só para hospedar os binários publicamente, sem expor um token de acesso
dentro do app instalado.
