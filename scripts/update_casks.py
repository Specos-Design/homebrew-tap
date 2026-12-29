"""Update each cask's version and sha256 from its Sparkle appcast.

Every cask here downloads from updates.specos.design and declares
`livecheck` with `strategy :sparkle`. For each one, this script reads the
appcast's newest item and, when its build is newer than the cask's, downloads
the ZIP, records its sha256 and rewrites the cask. It prints the tokens it
changed, one per line, and appends them to $GITHUB_OUTPUT as `changed`.
"""

import hashlib
import os
import re
import sys
import urllib.request
import xml.etree.ElementTree as ElementTree
from pathlib import Path

SPARKLE = "{http://www.andymatuschak.org/xml-namespaces/sparkle}"


def fetch(url):
    request = urllib.request.Request(url, headers={"User-Agent": "specos-design-homebrew-tap"})
    with urllib.request.urlopen(request, timeout=120) as response:
        return response.read()


def field(pattern, text, cask):
    match = re.search(pattern, text, re.MULTILINE)
    if not match:
        sys.exit(f"{cask}: could not find {pattern!r}")
    return match


def update(path):
    text = path.read_text()
    token = path.stem
    version = field(r'^  version "([^"]+)"$', text, token).group(1)
    url_template = field(r'^  url "([^"]+)"$', text, token).group(1)
    feed_url = field(r'^    url "([^"]+)"\n    strategy :sparkle$', text, token).group(1)
    current_build = int(version.split(",")[1])

    items = list(ElementTree.fromstring(fetch(feed_url)).iter("item"))
    if not items:
        sys.exit(f"{token}: {feed_url} has no items")
    newest = max(items, key=lambda item: int(item.findtext(SPARKLE + "version")))
    build = int(newest.findtext(SPARKLE + "version"))
    short = newest.findtext(SPARKLE + "shortVersionString")
    if build <= current_build:
        return False

    expected_url = (
        url_template.replace("#{version.csv.first}", short).replace("#{version.csv.second}", str(build))
    )
    enclosure_url = newest.find("enclosure").get("url")
    if enclosure_url != expected_url:
        sys.exit(f"{token}: appcast enclosure {enclosure_url} does not match the cask URL {expected_url}")

    sha256 = hashlib.sha256(fetch(enclosure_url)).hexdigest()
    text = re.sub(r'^  version "[^"]+"$', f'  version "{short},{build}"', text, count=1, flags=re.MULTILINE)
    text = re.sub(r'^  sha256 "[0-9a-f]+"$', f'  sha256 "{sha256}"', text, count=1, flags=re.MULTILINE)
    path.write_text(text)
    print(f"{token}: {version} -> {short},{build}", file=sys.stderr)
    return True


def main():
    changed = [path.stem for path in sorted(Path("Casks").glob("*.rb")) if update(path)]
    for token in changed:
        print(token)
    output = os.environ.get("GITHUB_OUTPUT")
    if output:
        with open(output, "a") as handle:
            handle.write(f"changed={' '.join(changed)}\n")


if __name__ == "__main__":
    main()
