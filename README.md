# Depth Browser — downloads

Instaladores do **Depth Browser** e os metadados que o atualizador automático
consulta (`latest.yml` e equivalentes).

Este repositório **não contém código-fonte** — ele existe apenas para que os
apps já instalados consigam baixar as atualizações sem precisar de um token.

## Baixar

Pegue a versão mais recente em **[Releases](../../releases/latest)**.

| Sistema | Arquivo |
| --- | --- |
| Windows | `Depth-Browser-Setup-<versão>.exe` |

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

### Como conferir que o arquivo é o mesmo que foi publicado

Cada release traz um `latest.yml` com o hash SHA-512 do instalador. Compare
com o do arquivo que você baixou:

```powershell
$bytes = [System.IO.File]::ReadAllBytes("Depth-Browser-Setup-1.0.1.exe")
[Convert]::ToBase64String([System.Security.Cryptography.SHA512]::Create().ComputeHash($bytes))
```

O resultado deve ser idêntico ao campo `sha512` do `latest.yml` da mesma
release. Batendo, o arquivo é exatamente o que o build gerou.

## Atualizações

Depois de instalado, o Depth se atualiza sozinho: verifica ao abrir e a cada
3 horas, baixa em segundo plano e avisa quando estiver pronto.

O download é **incremental** — compara a versão instalada com a nova e busca
só os trechos que mudaram, em vez do instalador inteiro.
