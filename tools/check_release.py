"""Check the Helios GT release archive against the Git working tree without extracting it."""

import argparse
from pathlib import Path
import re
import stat
import subprocess
import sys
from zipfile import BadZipFile, ZipFile
import zlib


ROOT = Path(__file__).resolve().parents[1]
READMES = ("README.md", "README.pt-BR.md")
PROPERTIES = "shaders/shaders.properties"
LANGUAGES = ("shaders/lang/pt_BR.lang", "shaders/lang/en_US.lang")
REQUIRED = {*READMES, "LICENSE", PROPERTIES, *LANGUAGES}
SHADER_FILE = re.compile(
    r"shaders/(?:(?:(?:program|world0|world1|world-1)/)?\w+\.(?:vsh|fsh)"
    r"|lib/\w+\.glsl|(?:block|item|entity|shaders)\.properties|lang/(?:pt_BR|en_US)\.lang)",
    re.ASCII,
)
VERSION = r"(?:0|[1-9][0-9]*)(?:\.(?:0|[1-9][0-9]*)){2}"
# Heuristics only. Never print a suspected value or an untrusted archive name.
PRIVATE = re.compile(
    r"(?i)\b[a-z]:[\\/](?!/)|file://|[/\\](?:Users|home|AppData)[/\\]"
    r"|[\w.+-]+@[\w.-]+\.\w+|\b(?:\d{1,3}\.){3}\d{1,3}\b"
    r"|\b(?:password|passwd|api[_-]?key|token|secret)\s*[:=]\s*\S"
    r"|\b(?:github_pat_|gh[pousr]_)[a-z0-9_]{15,}|-----BEGIN [A-Z ]*PRIVATE KEY-----"
)


class AuditError(Exception):
    """A safe diagnostic that contains no user input."""


def working_tree():
    listing = subprocess.run(
        ["git", "ls-files", "-z", "--", "shaders/", "LICENSE", *READMES],
        cwd=ROOT, capture_output=True, check=True,
    ).stdout.decode("utf-8").split("\0")
    files = {}
    for name in filter(None, listing):
        if name in files or not (name in REQUIRED or SHADER_FILE.fullmatch(name)):
            raise AuditError("Arquivo de distribuição inesperado ou em conflito no Git.")
        path = ROOT / name
        if path.resolve() != path or not path.is_file():
            raise AuditError("Arquivo ausente ou link na árvore do pacote.")
        files[name] = path.read_bytes()
    return files


def check_sources(files, filename, tag):
    if not REQUIRED.issubset(files):
        raise AuditError("Faltam arquivos obrigatórios no repositório.")
    text = {}
    for name, data in files.items():
        value = data.decode("utf-8")
        if PRIVATE.search(value):
            raise AuditError("Possíveis dados privados no conteúdo. Revise localmente.")
        if "\0" in value or value.startswith("\ufeff"):
            raise AuditError("Use texto UTF-8 sem BOM nos arquivos do pacote.")
        text[name] = value

    match = re.match(r"# Helios GT (" + VERSION + r") \|", text[PROPERTIES])
    if not match:
        raise AuditError("Versão inválida em shaders.properties.")
    version = match[1]
    if tag is not None and tag != f"v{version}":
        raise AuditError("A tag proposta diverge da versão do pacote.")
    if filename != f"Helios.GT.v{version}.zip":
        raise AuditError("O nome do ZIP diverge da versão do pacote.")
    for name in LANGUAGES:
        if not text[name].startswith(f"# Helios GT {version} |"):
            raise AuditError("Versão divergente nas traduções.")
    for name in READMES:
        title = text[name].partition("\n")[0].rstrip()
        installation = re.search(r"Helios\.GT\.v[\d.]+\.zip", text[name])
        if title != f"# Helios GT {version}" or not installation or installation[0] != filename:
            raise AuditError("Confira a versão do título e da instalação nos dois READMEs.")
    for name, value in text.items():
        if name.endswith((".vsh", ".fsh")):
            other = ".vsh" if name.endswith(".fsh") else ".fsh"
            if name[:-4] + other not in files:
                raise AuditError("Programa sem par de vértice e fragmento.")
        for include in re.findall(r'^\s*#include\s+"(/[^"]+)"', value, re.M):
            if "shaders" + include not in files:
                raise AuditError("Referência de shader ausente no pacote.")
    return version


def check_archive(archive, files):
    members = archive.infolist()
    if archive.comment or len(members) != len(files):
        raise AuditError("O ZIP tem comentário ou contagem de arquivos inesperada.")
    seen = set()
    for member in members:
        name = member.filename
        kind = stat.S_IFMT(member.external_attr >> 16)
        if name != member.orig_filename or name not in files or name in seen:
            raise AuditError("Entrada proibida, inesperada ou repetida no ZIP.")
        seen.add(name)
        if kind not in (0, stat.S_IFREG) or member.flag_bits & 1 or member.external_attr & 0x10:
            raise AuditError("O ZIP contém link, arquivo especial ou criptografia.")
        if member.comment or member.extra:
            raise AuditError("Metadados adicionais no ZIP exigem revisão.")
        # Bound the read by the reviewed file size. Reading also checks the ZIP CRC.
        if member.file_size != len(files[name]) or archive.read(member) != files[name]:
            raise AuditError("Conteúdo do ZIP diferente da cópia de trabalho.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("zip", type=Path, help="Helios.GT.vX.Y.Z.zip")
    parser.add_argument("--tag", help="Proposed release tag, e.g. vX.Y.Z")
    args = parser.parse_args()
    try:
        files = working_tree()
        version = check_sources(files, args.zip.name, args.tag)
        with ZipFile(args.zip) as archive:
            check_archive(archive, files)
        # Run only repository tests, never code from the ZIP. Keep diagnostics local.
        tests = subprocess.run(
            [sys.executable, "-B", "-m", "unittest", "discover", "-s", "tests"],
            cwd=ROOT, capture_output=True,
        )
        if tests.returncode:
            raise AuditError("Testes falharam. Execute a suíte localmente para investigar.")
    except AuditError as error:
        print(error, file=sys.stderr)
        return 1
    except (BadZipFile, EOFError, OSError, RuntimeError, ValueError, subprocess.CalledProcessError, zlib.error):
        print("Não foi possível validar o Git, os arquivos UTF-8 ou a integridade do ZIP.", file=sys.stderr)
        return 1
    print(f"Helios GT {version} - {len(files)} arquivos conferidos - testes aprovados.")
    print("Revise manualmente a privacidade e os créditos antes de publicar.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
