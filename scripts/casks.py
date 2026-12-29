"""Keep the casks in step with the apps' Sparkle feeds.

    python3 -I scripts/casks.py update
        For each cask, read its Sparkle feed. When the newest build is newer than
        the cask's, download the ZIP, record its sha256 and rewrite the cask.
        Prints the changed tokens and appends `changed=<tokens>` to $GITHUB_OUTPUT.

    python3 -I scripts/casks.py fetch <token> <destination>
        Download the cask's ZIP to <destination> and check it against the cask's
        sha256.

updates.specos.design is a custom domain on the R2 bucket specos-update, behind
Cloudflare Bot Fight Mode, which challenges requests from CI runners. Files on
that host are therefore read through the R2 API with a read-only token from
R2_ACCOUNT_ID, R2_ACCESS_KEY_ID and R2_SECRET_ACCESS_KEY.
"""

import hashlib
import os
import re
import subprocess
import sys
import xml.etree.ElementTree as ElementTree
from pathlib import Path
from urllib.parse import urlparse

SPARKLE = "{http://www.andymatuschak.org/xml-namespaces/sparkle}"
R2_BUCKETS = {"updates.specos.design": "specos-update"}
EMPTY_PAYLOAD_SHA256 = "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"


def fetch(url):
    parsed = urlparse(url)
    bucket = R2_BUCKETS.get(parsed.hostname)
    if bucket is None:
        sys.exit(f"{url} is not on a known R2 host.")
    names = ("R2_ACCOUNT_ID", "R2_ACCESS_KEY_ID", "R2_SECRET_ACCESS_KEY")
    account_id, access_key_id, secret_access_key = (os.environ.get(name, "") for name in names)
    if not (account_id and access_key_id and secret_access_key):
        sys.exit("R2_ACCOUNT_ID, R2_ACCESS_KEY_ID and R2_SECRET_ACCESS_KEY are required.")
    endpoint = f"https://{account_id}.r2.cloudflarestorage.com/{bucket}{parsed.path}"
    # curl reads the key pair from stdin so it stays out of the process list.
    result = subprocess.run(
        [
            "curl", "--config", "-", "--silent", "--show-error", "--fail",
            "--aws-sigv4", "aws:amz:auto:s3",
            "--header", f"x-amz-content-sha256: {EMPTY_PAYLOAD_SHA256}",
            endpoint,
        ],
        input=f'user = "{access_key_id}:{secret_access_key}"\n'.encode(),
        capture_output=True,
    )
    if result.returncode != 0:
        sys.exit(f"Could not read {parsed.path} from R2: {result.stderr.decode().strip()}")
    return result.stdout


def field(pattern, text, token):
    match = re.search(pattern, text, re.MULTILINE)
    if not match:
        sys.exit(f"{token}: could not find {pattern!r}")
    return match.group(1)


def read_cask(path):
    text = path.read_text()
    token = path.stem
    return {
        "path": path,
        "text": text,
        "token": token,
        "version": field(r'^  version "([^"]+)"$', text, token),
        "sha256": field(r'^  sha256 "([0-9a-f]{64})"$', text, token),
        "url": field(r'^  url "([^"]+)"$', text, token),
        "feed": field(r'^    url "([^"]+)"\n    strategy :sparkle$', text, token),
    }


def expand(url_template, short, build):
    return url_template.replace("#{version.csv.first}", short).replace("#{version.csv.second}", build)


def update_cask(cask):
    current_build = int(cask["version"].split(",")[1])

    items = list(ElementTree.fromstring(fetch(cask["feed"])).iter("item"))
    if not items:
        sys.exit(f"{cask['token']}: {cask['feed']} has no items")
    newest = max(items, key=lambda item: int(item.findtext(SPARKLE + "version")))
    build = newest.findtext(SPARKLE + "version")
    short = newest.findtext(SPARKLE + "shortVersionString")
    if int(build) <= current_build:
        return False

    url = expand(cask["url"], short, build)
    enclosure_url = newest.find("enclosure").get("url")
    if enclosure_url != url:
        sys.exit(f"{cask['token']}: appcast enclosure {enclosure_url} does not match the cask URL {url}")

    sha256 = hashlib.sha256(fetch(url)).hexdigest()
    text = cask["text"]
    text = re.sub(r'^  version "[^"]+"$', f'  version "{short},{build}"', text, count=1, flags=re.MULTILINE)
    text = re.sub(r'^  sha256 "[0-9a-f]+"$', f'  sha256 "{sha256}"', text, count=1, flags=re.MULTILINE)
    cask["path"].write_text(text)
    print(f"{cask['token']}: {cask['version']} -> {short},{build}", file=sys.stderr)
    return True


def update():
    casks = [read_cask(path) for path in sorted(Path("Casks").glob("*.rb"))]
    changed = [cask["token"] for cask in casks if update_cask(cask)]
    for token in changed:
        print(token)
    output = os.environ.get("GITHUB_OUTPUT")
    if output:
        with open(output, "a") as handle:
            handle.write(f"changed={' '.join(changed)}\n")


def fetch_zip(token, destination):
    cask = read_cask(Path("Casks") / f"{token}.rb")
    short, build = cask["version"].split(",")
    data = fetch(expand(cask["url"], short, build))
    if hashlib.sha256(data).hexdigest() != cask["sha256"]:
        sys.exit(f"{token}: the ZIP does not match the cask's sha256")
    Path(destination).write_bytes(data)


def main():
    if sys.argv[1:] == ["update"]:
        update()
    elif len(sys.argv) == 4 and sys.argv[1] == "fetch":
        fetch_zip(sys.argv[2], sys.argv[3])
    else:
        sys.exit(__doc__)


if __name__ == "__main__":
    main()
