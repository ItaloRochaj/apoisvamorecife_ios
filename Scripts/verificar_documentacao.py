#!/usr/bin/env python3
"""Confere links locais e anchors Markdown, sem acessar serviços externos."""
import datetime
import json
import os
import re
import unicodedata
from pathlib import Path
from urllib.parse import unquote, urlsplit


ROOT = Path(__file__).resolve().parent.parent
SKIP = {".git", "node_modules", "DerivedData", ".build", "__pycache__", ".local"}
LINK = re.compile(r'!?\[[^\]]*\]\((<[^>]+>|[^\s)]+)(?:\s+[\'"].*?[\'"])?\)')
IMAGE = re.compile(r'<img\b[^>]*\bsrc=[\'"]([^\'"]+)[\'"]', re.I)


def markdown_files():
    for base, directories, files in os.walk(ROOT):
        directories[:] = [name for name in directories
                          if name not in SKIP and not name.endswith((".xcarchive", ".xcresult"))
                          and not (Path(base).relative_to(ROOT) == Path("Distribuicao")
                                   and name in {"Logs", "Arquivos", "Exportacao"})]
        for name in files:
            if name.endswith(".md"):
                yield Path(base) / name


def without_code(text):
    return re.sub(r'^```[^\n]*\n.*?^```\s*$', '', text, flags=re.M | re.S)


def anchors(path):
    text = without_code(path.read_text())
    result = set(re.findall(r'\bid=[\'"]([^\'"]+)[\'"]', text))
    counts = {}
    for heading in re.findall(r'^#{1,6}\s+(.+?)\s*#*$', text, flags=re.M):
        slug = unicodedata.normalize("NFC", heading.lower())
        slug = re.sub(r'<[^>]+>', '', slug).replace('`', '')
        slug = ''.join(c for c in slug if c.isalnum() or c in ' _-')
        slug = slug.replace(' ', '-')
        suffix = counts.get(slug, 0)
        result.add(slug if not suffix else f"{slug}-{suffix}")
        counts[slug] = suffix + 1
    return result


def main():
    files = sorted(markdown_files())
    errors, checked = [], 0
    for path in files:
        text = without_code(path.read_text())
        targets = [match.group(1).strip('<>') for match in LINK.finditer(text)]
        targets += IMAGE.findall(text)
        for target in targets:
            parsed = urlsplit(target)
            if parsed.scheme or parsed.netloc:
                continue
            checked += 1
            destination = ((path.parent / unquote(parsed.path)).resolve()
                           if parsed.path else path)
            error = None
            if not destination.exists():
                error = "destino local ausente"
            elif parsed.fragment and destination.suffix == '.md':
                if unquote(parsed.fragment) not in anchors(destination):
                    error = "anchor ausente"
            if error:
                errors.append({"file": str(path.relative_to(ROOT)),
                               "target": target, "error": error})
    report = {"generatedAt": datetime.datetime.now().astimezone().isoformat(),
              "scope": "links e anchors locais; sem teste de app ou HTTP externo",
              "markdownFiles": len(files), "localReferencesChecked": checked,
              "passed": not errors, "errors": errors}
    output = ROOT / 'docs/evidencias/2026-12-31/verificacao-documental.json'
    output.parent.mkdir(parents=True, exist_ok=True)
    output.write_text(json.dumps(report, ensure_ascii=False, indent=2) + '\n')
    print(json.dumps(report, ensure_ascii=False, indent=2))
    return 1 if errors else 0


if __name__ == '__main__':
    raise SystemExit(main())
