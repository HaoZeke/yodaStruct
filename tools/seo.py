#!/usr/bin/env python3
"""Add SEO and plain-text index metadata to every generated Sphinx HTML page."""

from __future__ import annotations

import html
import json
from pathlib import Path
import re
import sys

from validate_seo import BASE_URL, DOI_URL, canonical_url

SITE_TITLE = "dseams Lua API | Molecular Simulation Structure Analysis"
SITE_DESCRIPTION = (
    "Lua and Fennel library for water, ice, cage, ring, and bond-order "
    "analysis with the d-SEAMS molecular simulation engine."
)
REPOSITORY = "https://github.com/d-SEAMS/yodaStruct"
IMAGE_URL = "https://dseams.info/images/og-card.png"
REPO_ROOT = Path(__file__).resolve().parent.parent


def package_version() -> str:
    meson = REPO_ROOT / "meson.build"
    if meson.is_file():
        match = re.search(
            r"(?m)^\s*version\s*:\s*'([^']+)'", meson.read_text(encoding="utf-8")
        )
        if match:
            return match.group(1)
    return ""


def attributes(tag: str) -> dict[str, str]:
    return {
        name.lower(): html.unescape(value)
        for name, _, value in re.findall(
            r"""([:\w-]+)\s*=\s*(["'])(.*?)\2""", tag, flags=re.DOTALL
        )
    }


def strip_existing_metadata(document: str) -> str:
    def keep_meta(match: re.Match[str]) -> str:
        attrs = attributes(match.group(0))
        name = attrs.get("name", "").lower()
        prop = attrs.get("property", "").lower()
        if name in {
            "description",
            "twitter:card",
            "twitter:title",
            "twitter:description",
            "twitter:image",
        }:
            return ""
        if prop.startswith("og:"):
            return ""
        return match.group(0)

    def keep_link(match: re.Match[str]) -> str:
        attrs = attributes(match.group(0))
        rel = attrs.get("rel", "").lower().split()
        if "canonical" in rel:
            return ""
        if "alternate" in rel and attrs.get("title") == "LLMs Index":
            return ""
        return match.group(0)

    document = re.sub(r"<meta\b[^>]*>", keep_meta, document, flags=re.IGNORECASE)
    return re.sub(r"<link\b[^>]*>", keep_link, document, flags=re.IGNORECASE)


def document_title(document: str, page: Path, root: Path) -> str:
    match = re.search(
        r"<title\b[^>]*>(.*?)</title>", document, re.IGNORECASE | re.DOTALL
    )
    if not match:
        raise ValueError(f"{page.relative_to(root)} has no title element")
    return re.sub(r"<[^>]+>", "", html.unescape(match.group(1))).strip()


def structured_data(
    canonical: str, title: str, description: str, version: str
) -> dict[str, object]:
    citation = {"@type": "ScholarlyArticle", "@id": DOI_URL}
    common = {
        "name": title,
        "description": description,
        "url": canonical,
        "codeRepository": REPOSITORY,
        "license": "https://spdx.org/licenses/MIT.html",
        "citation": citation,
    }
    app_node: dict[str, object] = {
        "@type": "SoftwareApplication",
        **common,
        "applicationCategory": "ScientificApplication",
        "operatingSystem": "Linux, macOS",
    }
    code_node: dict[str, object] = {
        "@type": "SoftwareSourceCode",
        **common,
        "programmingLanguage": ["Lua", "Fennel", "C++"],
        "runtimePlatform": "Lua",
    }
    if version:
        app_node["softwareVersion"] = version
        code_node["version"] = version
    return {
        "@context": "https://schema.org",
        "@graph": [app_node, code_node],
    }


def publish_llms(root: Path) -> None:
    llms_src = REPO_ROOT / "llms.txt"
    if not llms_src.is_file():
        raise ValueError(f"missing {llms_src}")
    llms_text = llms_src.read_text(encoding="utf-8")
    (root / "llms.txt").write_text(llms_text, encoding="utf-8")

    sections = [llms_text.strip()]
    readme = REPO_ROOT / "README.md"
    if readme.is_file():
        sections.append(
            "<!-- source: README.md -->\n\n"
            + readme.read_text(encoding="utf-8").strip()
        )
    docs_src = REPO_ROOT / "docs" / "source"
    if docs_src.is_dir():
        for page in sorted(docs_src.rglob("*.rst")):
            rel = page.relative_to(REPO_ROOT).as_posix()
            sections.append(
                f"<!-- source: {rel} -->\n\n"
                + page.read_text(encoding="utf-8").strip()
            )
    (root / "llms-full.txt").write_text(
        "\n\n---\n\n".join(sections) + "\n", encoding="utf-8"
    )


def enhance(root: Path) -> None:
    pages = sorted(root.rglob("*.html"))
    if not pages:
        raise ValueError(f"no HTML pages found under {root}")
    version = package_version()

    for page in pages:
        document = page.read_text(encoding="utf-8")
        title = document_title(document, page, root)
        canonical = canonical_url(root, page)
        page_name = title.removesuffix(f" - {SITE_TITLE}")
        description = (
            SITE_DESCRIPTION
            if page == root / "index.html"
            else f"{page_name}. {SITE_DESCRIPTION}"
        )
        document = strip_existing_metadata(document)
        escaped_title = html.escape(title, quote=True)
        escaped_description = html.escape(description, quote=True)
        escaped_url = html.escape(canonical, quote=True)
        metadata = f"""
<meta name="description" content="{escaped_description}">
<link rel="canonical" href="{escaped_url}">
<link rel="alternate" type="text/plain" title="LLMs Index" href="{BASE_URL}llms.txt">
<meta property="og:type" content="website">
<meta property="og:site_name" content="{html.escape(SITE_TITLE, quote=True)}">
<meta property="og:title" content="{escaped_title}">
<meta property="og:description" content="{escaped_description}">
<meta property="og:url" content="{escaped_url}">
<meta property="og:image" content="{IMAGE_URL}">
<meta name="twitter:card" content="summary_large_image">
<meta name="twitter:title" content="{escaped_title}">
<meta name="twitter:description" content="{escaped_description}">
<meta name="twitter:image" content="{IMAGE_URL}">
<script type="application/ld+json">{json.dumps(structured_data(canonical, title, description, version), separators=(",", ":"))}</script>
"""
        document, count = re.subn(
            r"(</title>)",
            lambda match: f"{match.group(1)}{metadata}",
            document,
            count=1,
            flags=re.IGNORECASE,
        )
        if count != 1:
            raise ValueError(f"could not add metadata to {page.relative_to(root)}")
        page.write_text(document, encoding="utf-8")

    (root / "robots.txt").write_text(
        "User-agent: *\n"
        "Allow: /\n"
        "Content-Signal: search=yes, ai-input=yes, ai-train=yes\n"
        "\n"
        f"Sitemap: {BASE_URL}sitemap.xml\n"
        "\n"
        f"# Markdown index: {BASE_URL}llms.txt\n"
        f"# Full documentation: {BASE_URL}llms-full.txt\n",
        encoding="utf-8",
    )
    publish_llms(root)


def main() -> int:
    if len(sys.argv) != 2:
        print(f"usage: {Path(sys.argv[0]).name} SITE", file=sys.stderr)
        return 2
    try:
        enhance(Path(sys.argv[1]))
    except ValueError as error:
        print(error, file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
