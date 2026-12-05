---
name: fruta-master-export
description: Monta o episódio a partir dos clipes aprovados do Grok (corte seco ou transição), apara silêncios, enquadra 720x1264 em 1080x1920 sem distorcer, normaliza a voz em -14 LUFS, exporta o master H.264 e prepara a publicação (título, hashtags, rótulo de IA, registro). Use para "montar", "exportar", "master", "transição", "juntar os clipes", "pronto pra postar".
---

# fruta-master-export

Inclui o antigo "transition-editor". Uma codificação só, originais intocados, nada sobrescrito.

## Pré-requisito
Todos os clipes do episódio com QA `APROVADO` ou `CORRIGIR` com corte definido
(`fruta-video-audit`). Nomes `animNN.mp4` ou `V01_C03_TAKE02_ORIGINAL.mp4` na mesma pasta.

## Montagem automática
```
python ferramentas/fruta_master.py <pasta_clipes> --saida <06 — Vídeos prontos/EP> --episodio V01 [--transicao fade:0.25] [--simular]
```
O script:
1. ordena pelo número da cena;
2. apara silêncio morto (início > 0,35 s, cauda > 0,6 s) — achado real: até 2,2 s por clipe;
3. `scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920` — **corrige o bug do preset antigo**
   (`scale=1080:1920` esticava 720×1264 em 1,3 %);
4. descarta a capa mjpeg que o Grok embute;
5. corte seco (padrão) ou `xfade` + `acrossfade`;
6. `loudnorm` −14 LUFS / −1,5 dBTP; H.264 High CRF 18 (teto 16 Mb/s), GOP 2 s fechado, yuv420p, BT.709,
   AAC 48 kHz 192 kb/s, faststart; fps = o do Grok (24) salvo `--fps`;
7. grava `<EP>_MASTER_vNNN.mp4` (nunca sobrescreve) + `_montagem_usada.json` + QA do master.

Cortes manuais: `montagem.json` com `in`/`out` por clipe (ver docstring do script).

## Transições (quando usar)
Novelinha de diálogo = **corte seco** entre falas (ritmo). Usar transição só para:
- salto de tempo ("seis meses depois"): `fadeblack:0.4`;
- troca de lugar: `fade:0.25` ou `slideleft:0.3`;
- flashback: `fadewhite:0.3`.
Lista válida no script (`TRANSICOES`). Efeitos sonoros (whoosh, impacto) e CTA final ficam no CapCut.

## CapCut (o que continua manual)
Trilha licenciada (biblioteca comercial do TikTok/CapCut), SFX, CTA, capa. Exportar do CapCut em
1080×1920, 24/30 fps conforme os clipes, e **rodar o QA de master no arquivo exportado**:
`python ferramentas/fruta_qa.py master <arquivo> --alvo 65-85`.
Legenda: BR opcional; DE obrigatória em alemão. A legenda não pode cobrir rosto nem a área da UI
(margem segura: x 108–864, y 288–1440 em 1080×1920).

## Publicação (só com autorização do Kainã)
- Arquivo: o master aprovado, sem passar por WhatsApp/Telegram (recomprime).
- Rótulo de conteúdo gerado por IA ligado no TikTok.
- Título/descrição/hashtags no idioma da conta; publicar só na conta do país da produção.
- Registrar em `01 — Método e Documentação/06_Qualidade_e_Publicacao/registro_publicacoes.csv`
  e ler métricas em 24 h / 72 h / 7 dias.
- Guardar prancha, cenas, clipes e projeto CapCut (prova de originalidade se houver contestação).

## Critérios de aprovação do master
- [ ] QA de master sem REPROVADO/CORRIGIR (1080×1920, h264/yuv420p, −14 LUFS ±1,5, pico ≤ −1 dBTP)
- [ ] Duração real ≥ 60 s e no alvo (65–85 s, salvo decisão diferente do Kainã)
- [ ] Gancho audível no 1º segundo (primeiro som ≤ 0,3 s)
- [ ] Assistido inteiro no celular, com fone e no alto-falante
- [ ] Aprovação explícita do Kainã antes de postar
