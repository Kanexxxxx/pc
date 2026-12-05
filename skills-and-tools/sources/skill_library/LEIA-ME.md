# Biblioteca de skills

Cada projeto usa **só as skills dele**. As skills ficam guardadas aqui, numa pasta que o Claude **não** carrega sozinho, e cada projeto copia só as que vai usar.

## Por que assim
Tudo o que fica em `C:\Users\Kanex\.claude\skills` entra em **toda** sessão de **todo** projeto, e de cada agente também. Com 468 skills ali, cada conversa começava pesada. Desde 18/11/2026 a pasta global só guarda o que o app do Claude gerencia sozinho (`synced` e `learned`).

## Onde fica cada coisa
| O quê | Onde |
|---|---|
| Biblioteca (todas as skills) | `C:\Users\Kanex\Skills-Biblioteca\skills\` |
| Agentes (71, do ECC) | `agentes\` (instalar com `-Agentes <nomes>`, vão para `.claude\agents\` do projeto) |
| O que cada skill e agente faz | `CATALOGO.md` |
| Skills de cada projeto | `pacotes\<projeto>.txt` |
| Skills em uso num projeto | `<pasta do projeto>\.claude\skills\` |
| Backup na nuvem | repositório privado `Kanexxxxx/grok` no GitHub |

## Como usar (o Claude faz isso por você, basta pedir)
```powershell
cd C:\Users\Kanex\Skills-Biblioteca
.\instalar.ps1 -Buscar blender                                          # procurar no catálogo
.\instalar.ps1 -Projeto "C:\Users\Kanex\Xinka" -Skills caveman,defuddle  # instalar skills avulsas
.\instalar.ps1 -Projeto "C:\Users\Kanex\Xinka" -Pacote xinka             # reinstalar o pacote inteiro
python -I ferramentas\gerar_catalogo.py                                 # atualizar catálogo e pacotes
```
Depois de instalar, reinicie a sessão do Claude naquele projeto.

## Regras
- Instale só o que ajuda o projeto. Antes de instalar, pergunte: "isso evita erro ou retrabalho aqui?"
- Skill nova vinda da internet: leia o conteúdo antes, guarde aqui em `skills\`, rode o `gerar_catalogo.py` e só depois instale no projeto.
- Nunca coloque skills de volta em `C:\Users\Kanex\.claude\skills`.

## Quando faltar ferramenta
Veja a regra completa em `C:\Users\Kanex\.claude\CLAUDE.md`. Resumo: avisar o dono, procurar aqui, depois na internet, ler antes, guardar aqui e instalar só no projeto.
