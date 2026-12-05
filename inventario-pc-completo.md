# Inventário local do PC

Gerado em 2026-12-05. Os arquivos CSV ao lado contêm as listagens completas obtidas nesta sessão.

## Resumo

- Sistema: Microsoft Windows 11 Pro (64 bits), versão 10.0.26300, build 26300.
- WinGet export: 64 IDs reconhecidos; 93 nomes sem ID, 15 avisos de versão e 2 itens com aceite/licença (detalhes nos CSVs).
- Hardware: ASUS TUF GAMING A520M-PLUS II, AMD Ryzen 7 5700X, NVIDIA GeForce RTX 4060, aproximadamente 16 GB RAM, Windows 11 Pro build 26300.
- Drivers listados: 82 registros sem IDs de hardware; veja drivers-instalados.csv.
- Arquivos de agentes locais: 83.
- Interpreters Python: 13 registros entre Python Launcher e uv; veja interpreters-python.csv.
- Programas registrados no Windows: 150 registros de desinstalação e 148 nomes distintos.
- Pacotes Appx/MSIX da conta atual: 136.
- Atalhos registrados no menu Iniciar: 171.
- Executáveis fora do diretório Windows encontrados no PATH desta sessão: 135.
- Entradas na lista unificada de programas, pacotes e atalhos: 643.
- Arquivos SKILL.md encontrados: 507 em .agents, 1 em arquivo/lixeira, 6 em skills do Codex, 1.205 no cache de plugins e 696 na biblioteca central.
  - Biblioteca central (não implica instalação): 696
  - Skills em .agents: 507 presentes e 1 arquivo na lixeira.
  - Skills do Codex: 6
  - Skills em cache de plugins Codex: 1205
- Cache de plugins Codex presente em: created-by-me-remote, ecc, openai-bundled, openai-curated-remote, openai-primary-runtime.
- Volumes fixos visíveis: C:, G:, H:.

## Jogos e softwares de jogos detectados

- Lords of the Fallen — manifesto Steam, AppID 1501750.
- Fortnite — manifesto Epic Games.
- Overwatch — registro do Windows e pasta C:\Program Files (x86)\Overwatch.
- Roblox Player e Roblox Studio aparecem no registro; a lista não identifica experiências da conta.
- Wallpaper Engine e Steamworks Common Redistributables aparecem no Steam; são software/componente, não títulos de jogo.
- Valorant não foi confirmado. Há Riot Client/Vanguard, mas não foi detectada pasta do jogo.
- C:\XboxGames contém GameSave e Shaders; nenhum título Xbox foi detectado.

## Variáveis de ambiente

O CSV lista somente nomes e escopos (Machine, User e Process): 62 associações nome/escopo e 51 nomes distintos. Valores não foram exibidos nem gravados. O nome relacionado a credencial encontrado no escopo User é ELEVENLABS_API_KEY; o valor não foi incluído.

## Ferramentas e integrações

A lista completa de ferramentas disponíveis nesta sessão do Codex está em ferramentas-disponiveis-na-sessao.csv (1.006 nomes exatos, separados por integração). Acesso a uma integração nesta sessão não significa que o serviço esteja instalado como programa local.

## Arquivos completos

- README.md e README_RESTAURACAO.md: página inicial e roteiro de reinstalação.
- Restore-PC.ps1: importa o manifesto WinGet; pode restaurar ferramentas globais npm e pacotes Python 3.12/3.14 se os runtimes estiverem instalados.
- Restore-GrokSkillBackup.ps1: clona o backup privado grok em pasta separada. Restore-SkillsAndTools.ps1 restaura os arquivos locais incluídos neste repositório.
- programas-pacotes-e-atalhos.csv: registro do Windows, Appx/MSIX da conta atual, menu Iniciar, comandos no PATH, pacotes globais npm/Python e runtimes .NET.
- winget-packages.json, winget-itens-excecao.csv e winget-export-diagnostics.txt: pacote e diagnóstico do WinGet.
- jogos-detectados.csv: jogos/plataformas detectados por manifestos e pelo registro.
- hardware-do-pc.json, drivers-instalados.csv e interpreters-python.csv: especificações, drivers e runtimes sem IDs de hardware ou número de série.
- skills-e-localizacoes.csv, agentes-locais.csv e plugins-em-cache.csv: inventário de skills, agentes e cache. skills-and-tools/sources/ contém 21.501 arquivos reais, incluindo recursos e scripts, aproximadamente 394,74 MiB.
- skills-ausentes-no-backup-grok.csv: 200 nomes locais não encontrados no backup privado grok; os arquivos locais coletados também estão em skills-and-tools/sources/.
- variaveis-de-ambiente-apenas-nomes.csv: nomes e escopos, sem valores.
- ferramentas-disponiveis-na-sessao.csv: 1.006 nomes exatos de APIs da sessão Codex.

## Cache local de plugins Codex

Foram encontrados 25 diretórios de pacote no cache local. O arquivo plugins-em-cache.csv lista fornecedor, pacote, versão e caminho. Cache local não confirma sozinho que cada versão esteja ativa.

## Ferramentas e integrações disponíveis na sessão Codex

A tabela agrupa as 1.006 funções que esta sessão expôs. Os nomes completos estão no CSV. Essas funções são APIs da sessão, não necessariamente programas instalados no Windows.

| Integração | Funções |
|---|---:|
| aprendiz | 2 |
| artifact_session | 3 |
| codex_app | 45 |
| codex_document_control | 3 |
| Core APIs | 12 |
| figma | 53 |
| gda_mcp | 80 |
| github | 89 |
| gmail | 34 |
| google_calendar | 10 |
| grok | 2 |
| higgsfield | 194 |
| hostinger | 34 |
| hostinger_wordpress_sites | 4 |
| linkedin | 1 |
| node_repl | 3 |
| pets | 11 |
| plugin_management | 6 |
| Roblox Studio | 82 |
| safety_settings | 5 |
| search_service | 1 |
| supabase | 37 |
| vercel | 295 |

## Skills e backup

A biblioteca local contém 686 nomes distintos. O backup privado grok contém skills em outra estrutura; 200 nomes da biblioteca local não aparecem no backup. Veja skills-ausentes-no-backup-grok.csv antes de formatar. A cópia inclui os arquivos de skills, scripts, ferramentas e recursos das quatro origens listadas em skills-and-tools/README.md. Foram excluídos históricos .git e 22 arquivos sinalizados por possível conteúdo sensível; skills-tools-secret-scan.csv registra somente caminhos e regras, nunca valores.

## Escopo e limites
- Os volumes G: e H: foram identificados, mas não foram percorridos recursivamente; a busca de jogos ficou nos manifestos dos launchers e pastas comuns.
- O WinGet concluiu a exportação local, mas o comando de listagem registrou falha ao atualizar a fonte; 64 IDs foram exportados e as exceções estão anexadas.
- Esta captura descreve as fontes consultadas; não é uma varredura binária de todos os arquivos do disco.

- Foram consultados os registros de desinstalação 64 bits, 32 bits e usuário, os pacotes Appx da conta atual, atalhos do menu Iniciar, comandos no PATH, manifestos de Steam/Epic, pastas comuns de jogos, cache de plugins e arquivos de skills.
- `Get-AppxPackage -AllUsers` foi negado pelo Windows; por isso os pacotes Appx de outras contas não puderam ser confirmados.
- Programas portáteis em pastas arbitrárias, ambientes virtuais de Python, arquivos executáveis que não constam nos registros nem no PATH, jogos em launchers sem manifesto acessível e dispositivos/perfis de outras contas podem não aparecer.
- `Skills-Biblioteca\skills` é um catálogo local (696 arquivos encontrados), não prova que cada item esteja instalado/ativo. O cache de plugins pode conter versões antigas.



