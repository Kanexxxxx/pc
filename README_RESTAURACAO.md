# Kit de reinstalação do PC

Inventário capturado em 5 de dezembro de 2026. O repositório `Kanexxxxx/pc` está público. Os arquivos guardam nomes e metadados de programas, hardware, skills e variáveis de ambiente; nenhum valor de variável, token ou chave foi incluído.

## Restauração automática

1. Depois de instalar o Windows e conectar à internet, baixe o ZIP deste repositório pelo GitHub. Não é necessário instalar Git para baixar o ZIP.
2. Extraia a pasta e abra PowerShell nela.
3. Faça uma prévia sem instalar nada:

   ```powershell
   .\Restore-PC.ps1 -WhatIf
   ```

4. Para importar os 64 pacotes WinGet reconhecidos:

   ```powershell
   .\Restore-PC.ps1
   ```

   Por padrão, o WinGet instala as versões atuais disponíveis. Para tentar as versões registradas no inventário, use `-UsePinnedWingetVersions`; algumas versões antigas já não estão disponíveis.

5. Feche e reabra o PowerShell depois da importação. Para restaurar as ferramentas globais do npm:

   ```powershell
   .\Restore-PC.ps1 -SkipWinGetImport -RestoreNpmGlobalTools
   ```

6. Para tentar recriar os pacotes globais do Python:

   ```powershell
   .\Restore-PC.ps1 -SkipWinGetImport -RestorePython312Packages -RestorePython314Packages
   ```

   A versão 3.14 vinha de um ambiente gerenciado por `uv`; se `py -3.14` ainda não existir, reinstale o Python 3.14/uv primeiro. Os pacotes Python ficam em `programas-pacotes-e-atalhos.csv`.

O script registra a execução em `%LOCALAPPDATA%\PC-Restore\Logs`. Ele não altera a política global do PowerShell, não lê valores de variáveis de ambiente, não restaura perfis/dados pessoais e não inicia downloads de jogos. Algumas instalações podem pedir elevação do Windows ou aceite do usuário.

## O que o WinGet não automatiza

O manifesto contém 64 identificadores que o WinGet reconheceu. A exportação também registrou 93 nomes sem identificador, 15 avisos de versão e 2 itens que exigem aceite de licença. O arquivo `winget-itens-excecao.csv` contém esses nomes; ele também inclui componentes do Windows, runtimes e drivers que o próprio Windows pode repor.

Após a importação automática, confira estas etapas:

- **Windows e drivers:** execute Windows Update primeiro. Depois, use o suporte oficial da ASUS para a placa-mãe TUF GAMING A520M-PLUS II; reinstale chipset AMD, rede/áudio Realtek e componentes ASUS/ROG conforme necessário. Instale o driver da NVIDIA GeForce RTX 4060 pelo canal oficial da NVIDIA. Não automatizei atualização de BIOS.
- **Contas e licenças:** entre novamente em Microsoft 365, iCloud, Google Drive, Kaspersky e demais serviços. A reinstalação do programa não recupera sessões ou licenças.
- **Jogos:** Steam, Epic Games Launcher e Battle.net estão no inventário de software. Entre nas contas e instale as bibliotecas: Lords of the Fallen (Steam), Fortnite (Epic) e Overwatch (Battle.net). Roblox Player também aparece instalado. O script não dispara downloads grandes de jogos.
- **Variáveis de ambiente:** `variaveis-de-ambiente-apenas-nomes.csv` lista apenas nomes e escopos. `ELEVENLABS_API_KEY` aparece no escopo User. Reinsira valores a partir do seu gerenciador de segredos; eles não estão neste repositório.
- **Skills:** `grok` é privado e requer autenticação no GitHub. `Restore-GrokSkillBackup.ps1` clona o backup para uma pasta separada sem sobrescrever a biblioteca. A estrutura do backup é diferente da biblioteca atual e 200 nomes locais não aparecem nele; veja `skills-ausentes-no-backup-grok.csv`. Não formate antes de preservar separadamente o conteúdo desses itens que você ainda usa.
- **Integrações do Codex:** `ferramentas-disponiveis-na-sessao.csv` registra as APIs que estavam disponíveis nesta sessão. Serviços como GitHub, Figma, Higgsfield, Gmail, Vercel e Supabase exigem reautenticação/reconexão na nova instalação do Codex; a lista de funções não reinstala nem autentica esses serviços.

## Arquivos do inventário

- `inventario-pc-completo.md`: resumo das fontes e limites da consulta.
- `programas-pacotes-e-atalhos.csv`: registro de desinstalação, Appx/MSIX da conta atual, menu Iniciar, comandos no PATH, npm, Python e runtimes .NET.
- `winget-packages.json`: manifesto de reinstalação para os 64 IDs reconhecidos.
- `winget-itens-excecao.csv` e `winget-export-diagnostics.txt`: avisos gerados pela exportação local do WinGet.
- `jogos-detectados.csv`: jogos/plataformas detectados por manifestos e pelo registro.
- `hardware-do-pc.json`, `drivers-instalados.csv` e `interpreters-python.csv`: hardware, versões de drivers e runtimes; números de série e IDs de hardware foram omitidos.
- `skills-e-localizacoes.csv`, `agentes-locais.csv`, `plugins-em-cache.csv` e `skills-ausentes-no-backup-grok.csv`: skills, agentes, cache e diferenças conhecidas entre a biblioteca atual e o backup.
- `variaveis-de-ambiente-apenas-nomes.csv`: somente nome e escopo, sem valores.
- `ferramentas-disponiveis-na-sessao.csv`: os 1.006 nomes exatos das funções expostas à sessão Codex.

## Limites conhecidos

- O Windows negou `Get-AppxPackage -AllUsers`; a lista Appx cobre somente a conta atual.
- Foram vistos os volumes C:, G: e H:, mas não fiz varredura recursiva dos volumes montados G:/H: nem de cada arquivo do disco.
- Não foram lidos arquivos `.env`, arquivos de configuração de aplicativos, credenciais salvas nem valores das variáveis de ambiente; somente nomes definidos nos escopos do Windows foram inventariados.
- O registro e o WinGet não cobrem todos os programas portáteis, ambientes virtuais, perfis, extensões de navegador ou conteúdo instalado por launchers sem manifesto acessível.
- Este kit reinstala aplicativos e ferramentas reconhecidos. Ele não substitui backup de documentos, projetos, configurações, jogos salvos, certificados ou dados pessoais.

