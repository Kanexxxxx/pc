"""Gera pacotes/<projeto>.txt (skills que cada projeto usa hoje) e CATALOGO.md.

Uso: python -I ferramentas/gerar_catalogo.py
"""
import re
from pathlib import Path

LIB = Path(r"C:\Users\Kanex\Skills-Biblioteca")
PROJETOS = {
    "nova-pasta-videos": Path(r"C:\Users\Kanex\OneDrive\Desktop\Nova pasta"),
    "xinka": Path(r"C:\Users\Kanex\Xinka"),
    "vitraya": Path(r"C:\Users\Kanex\VitrayaEtapas\1-whatsapp"),
    "claude-hub": Path(r"C:\Users\Kanex\Claude-Hub"),
    "frutas": Path(r"C:\Users\Kanex\FRUTAS"),
    "dark": Path(r"C:\Users\Kanex\dark"),
}


def descricao(skill_md: Path) -> str:
    try:
        txt = skill_md.read_text(encoding="utf-8", errors="replace")
    except OSError:
        return ""
    m = re.match(r"^---\s*\n(.*?)\n---", txt, re.S)
    if not m:
        return ""
    fm = m.group(1)
    d = re.search(r"^description:\s*(.*?)(?=^\w[\w-]*:|\Z)", fm, re.S | re.M)
    if not d:
        return ""
    s = d.group(1).strip()
    s = re.sub(r"^[>|][-+]?\s*", "", s)
    s = " ".join(s.split()).strip("'\"")
    return s


def main() -> None:
    (LIB / "pacotes").mkdir(exist_ok=True)
    uso: dict[str, list[str]] = {}
    for nome, pasta in PROJETOS.items():
        sk = sorted(p.name for p in (pasta / ".claude" / "skills").glob("*") if p.is_dir())
        (LIB / "pacotes" / f"{nome}.txt").write_text(
            f"# Pacote {nome} - pasta: {pasta}\n" + "\n".join(sk) + "\n", encoding="utf-8")
        for s in sk:
            uso.setdefault(s, []).append(nome)
        print(f"{nome}: {len(sk)} skills")

    linhas = [
        "# Catálogo da biblioteca de skills",
        "",
        "Gerado por `ferramentas/gerar_catalogo.py`. Coluna **Projetos** = pacotes que usam a skill hoje.",
        "",
        "| Skill | O que faz | Projetos |",
        "|---|---|---|",
    ]
    skills = sorted(p for p in (LIB / "skills").iterdir() if p.is_dir())
    for p in skills:
        d = descricao(p / "SKILL.md") or "(sem descrição)"
        if len(d) > 180:
            d = d[:177].rstrip() + "..."
        d = d.replace("|", "/")
        linhas.append(f"| `{p.name}` | {d} | {', '.join(uso.get(p.name, []))} |")
    agentes = sorted((LIB / "agentes").glob("*.md"))
    linhas += ["", "## Agentes", "", "Instalar com `instalar.ps1 -Projeto <pasta> -Agentes <nomes>` (vai para `.claude/agents`).", "",
               "| Agente | O que faz |", "|---|---|"]
    for a in agentes:
        d = descricao(a) or "(sem descrição)"
        if len(d) > 180:
            d = d[:177].rstrip() + "..."
        linhas.append(f"| `{a.stem}` | {d.replace('|', '/')} |")
    (LIB / "CATALOGO.md").write_text("\n".join(linhas) + "\n", encoding="utf-8")
    print(f"catalogo: {len(skills)} skills, {len(agentes)} agentes")


if __name__ == "__main__":
    main()
