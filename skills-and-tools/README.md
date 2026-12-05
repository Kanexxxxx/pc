# Skills, ferramentas e biblioteca local

Esta pasta guarda uma cópia dos arquivos locais coletados em 2026-12-05, mantendo os caminhos relativos dentro de cada origem. Inclui instruções SKILL.md, scripts, documentação, modelos, imagens, áudio e outros recursos associados.

| Origem no PC | Arquivos incluídos | Tamanho aproximado | SKILL.md |
|---|---:|---:|---:|
| C:\Users\Kanex\.agents\skills | 5.329 | 51,87 MiB | 507 |
| C:\Users\Kanex\.codex\skills | 53 | 0,31 MiB | 6 |
| C:\Users\Kanex\Skills-Biblioteca | 9.877 | 251,38 MiB | 695 |
| C:\Users\Kanex\.codex\plugins\cache | 6.242 | 91,18 MiB | 1.204 |
| **Total** | **21.501** | **394,74 MiB** | **2.412** |

Os caminhos completos e tamanhos por arquivo estão em skills-and-tools-file-manifest.csv. O relatório skills-tools-secret-scan.csv informa somente os caminhos e as regras dos 22 arquivos omitidos por nomes ou padrões que podem indicar credenciais ou conteúdo sensível. Nenhum valor encontrado foi registrado. O repositório é público; diretórios .git internos também ficaram fora porque contêm históricos, não arquivos necessários para restaurar as skills. A cópia, portanto, inclui todos os arquivos candidatos seguros encontrados, com essas exceções documentadas.

As origens são diferentes: algumas skills são arquivos locais editáveis; outras pertencem a caches de plugins gerenciados pelo Codex. A restauração padrão repõe a biblioteca e os diretórios .agents. Os diretórios gerenciados pelo Codex só são restaurados quando solicitado explicitamente.

## Restaurar após formatar

Extraia o ZIP do repositório e abra PowerShell nessa pasta. Primeiro confira uma prévia sem copiar:

~~~powershell
.\Restore-SkillsAndTools.ps1 -WhatIf
~~~

Restaure a biblioteca e os diretórios locais, preservando arquivos que já existam:

~~~powershell
.\Restore-SkillsAndTools.ps1
~~~

Para também restaurar skills, agentes e cache de plugins do Codex:

~~~powershell
.\Restore-SkillsAndTools.ps1 -RestoreCodexManaged -WhatIf
.\Restore-SkillsAndTools.ps1 -RestoreCodexManaged
~~~

Por padrão, o script não sobrescreve arquivos existentes. Para substituir arquivos com as versões deste backup, acrescente -OverwriteExisting. A opção -WhatIf mostra os destinos sem copiar.

O pacote não contém valores de variáveis de ambiente, tokens ou senhas. Reautentique os serviços e reponha segredos a partir do seu gerenciador seguro. Alguns dos arquivos omitidos podem ser falsos positivos e precisarão de revisão local antes de eventual inclusão numa cópia privada.
