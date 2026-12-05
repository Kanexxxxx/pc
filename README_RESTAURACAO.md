# Kit de reinstalação do PC

Inventário capturado em 5 de dezembro de 2026. O repositório Kanexxxxx/pc está público. Os arquivos guardam metadados de programas, hardware e variáveis de ambiente; nenhum valor de variável, token ou chave foi incluído.

## Aplicativos e runtimes

1. Depois de instalar o Windows e conectar à internet, baixe e extraia o ZIP deste repositório.
2. Abra PowerShell na pasta extraída e confira a prévia:

   ~~~powershell
   .\Restore-PC.ps1 -WhatIf
   ~~~

3. Para importar os 64 pacotes WinGet reconhecidos:

   ~~~powershell
   .\Restore-PC.ps1
   ~~~

   Por padrão, o WinGet instala as versões atuais disponíveis. Para tentar as versões registradas no inventário, use -UsePinnedWingetVersions; algumas versões antigas já não estão disponíveis.

4. Feche e reabra o PowerShell depois da importação. Para restaurar ferramentas globais do npm:

   ~~~powershell
   .\Restore-PC.ps1 -SkipWinGetImport -RestoreNpmGlobalTools
   ~~~

5. Para tentar recriar pacotes globais do Python:

   ~~~powershell
   .\Restore-PC.ps1 -SkipWinGetImport -RestorePython312Packages -RestorePython314Packages
   ~~~

   Python 3.14 vinha de ambiente gerenciado por uv; se py -3.14 ainda não existir, reinstale Python 3.14/uv primeiro. Os pacotes ficam em programas-pacotes-e-atalhos.csv.

O script registra a execução em %LOCALAPPDATA%\PC-Restore\Logs. Ele não altera a política global do PowerShell, não lê valores de variáveis de ambiente, não restaura perfis/dados pessoais e não inicia downloads de jogos.

## Skills, ferramentas e seus arquivos

A correção solicitada está incluída: o repositório contém os arquivos das skills e ferramentas locais, não somente seus nomes. Consulte skills-and-tools/README.md, o manifesto por arquivo e Restore-SkillsAndTools.ps1.

Prévia sem alterações:

~~~powershell
.\Restore-SkillsAndTools.ps1 -WhatIf
~~~

Restaure a biblioteca Skills-Biblioteca e os diretórios .agents mantendo arquivos existentes:

~~~powershell
.\Restore-SkillsAndTools.ps1
~~~

Os diretórios .codex podem ser gerenciados pelo próprio Codex. Para restaurá-los somente se você escolher:

~~~powershell
.\Restore-SkillsAndTools.ps1 -RestoreCodexManaged -WhatIf
.\Restore-SkillsAndTools.ps1 -RestoreCodexManaged
~~~

O script não sobrescreve arquivos existentes, a menos que acrescente -OverwriteExisting. A cópia exclui históricos internos .git e 22 arquivos sinalizados por padrões ou nomes potencialmente sensíveis. skills-tools-secret-scan.csv lista somente caminhos e regras; nenhum valor foi registrado. Como o repositório é público, esses arquivos não foram enviados.

## Itens que exigem passos manuais

- **Windows e drivers:** execute Windows Update. Depois, use o suporte oficial da ASUS para a placa-mãe TUF GAMING A520M-PLUS II; reinstale chipset AMD, rede/áudio Realtek e componentes ASUS/ROG conforme necessário. Instale o driver NVIDIA GeForce RTX 4060 pelo canal oficial. Não automatizei atualização de BIOS.
- **Contas e licenças:** entre novamente em Microsoft 365, iCloud, Google Drive, Kaspersky e outros serviços. Reinstalar o programa não recupera sessões nem licenças.
- **Jogos:** Steam, Epic Games Launcher e Battle.net constam no inventário. Entre nas contas e baixe Lords of the Fallen (Steam), Fortnite (Epic) e Overwatch (Battle.net). Roblox Player também aparece instalado. O script não inicia downloads grandes de jogos.
- **Variáveis de ambiente:** variaveis-de-ambiente-apenas-nomes.csv lista apenas nomes e escopos. ELEVENLABS_API_KEY aparece no escopo User. Reinsira o valor a partir do seu gerenciador de segredos.
- **Integrações Codex:** ferramentas-disponiveis-na-sessao.csv registra as APIs disponíveis nesta sessão. GitHub, Figma, Higgsfield, Gmail, Vercel, Supabase e outros serviços exigem reautenticação ou reconexão.

## Arquivos incluídos

- inventario-pc-completo.md: resumo das fontes e limites da consulta.
- programas-pacotes-e-atalhos.csv: registro do Windows, Appx/MSIX da conta atual, menu Iniciar, comandos no PATH, npm, Python e runtimes .NET.
- winget-packages.json, winget-itens-excecao.csv e winget-export-diagnostics.txt: manifesto e diagnóstico WinGet.
- jogos-detectados.csv: jogos e plataformas detectados.
- hardware-do-pc.json, drivers-instalados.csv e interpreters-python.csv: hardware, drivers e runtimes; números de série e IDs de hardware foram omitidos.
- skills-e-localizacoes.csv, agentes-locais.csv, plugins-em-cache.csv e skills-ausentes-no-backup-grok.csv: inventário de skills, agentes, cache e backup.
- skills-and-tools/sources/: arquivos reais das origens locais listadas no README desse pacote.
- skills-and-tools-file-manifest.csv e skills-tools-secret-scan.csv: manifesto integral e relatório de exclusões seguro.
- variaveis-de-ambiente-apenas-nomes.csv: nomes e escopos, sem valores.
- ferramentas-disponiveis-na-sessao.csv: nomes das APIs expostas à sessão Codex.

## Limites conhecidos

- O Windows negou Get-AppxPackage -AllUsers; a lista Appx cobre somente a conta atual.
- Os volumes G: e H: foram vistos, mas não foram varridos recursivamente.
- O inventário não lê valores de variáveis, arquivos .env ou credenciais.
- Programas portáteis, ambientes virtuais, perfis, extensões de navegador e conteúdo de launchers podem não aparecer nos registros.
- Este kit não substitui backup de documentos, projetos, configurações, saves, certificados ou dados pessoais.
