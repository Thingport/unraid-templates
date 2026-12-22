"""Checks what installing the template can't show: its fields, and that the README names the same tag."""

import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).parent.parent
# Community Applications wants all nine on every setting: https://ca.unraid.net/submit/help/repository-xml
ATTRIBUTES = {"Name", "Target", "Default", "Mode", "Description", "Type", "Display", "Required", "Mask"}

problems = []


def check(ok, problem):
    if not ok:
        problems.append(problem)


# Both throw on XML that isn't well-formed.
template = ET.parse(ROOT / "templates/thingport.xml").getroot()
profile = ET.parse(ROOT / "ca_profile.xml").getroot()

image = template.findtext("Repository", "")
# A major version's tag: an exact one would need raising with every release, and "latest" would move people to 2.0.
major = re.fullmatch(r"ghcr\.io/thingport/thingport:(\d+)", image)
check(major, f"<Repository> isn't on a major version's tag: {image}")
if major:
    check(f"the tag `{major[1]}`, the newest" in (ROOT / "README.md").read_text(), f"the README doesn't name tag {major[1]}")

for name in ("Name", "Overview", "Support", "Project", "Category", "Icon", "WebUI"):
    check(template.findtext(name, "").strip(), f"<{name}> is missing or empty")
# The icon is this repository's own. Its address only works once merged, so the file is checked instead.
RAW = "https://raw.githubusercontent.com/Thingport/unraid-templates/main/"
for file in (template, profile):
    icon = file.findtext("Icon", "").strip()
    path = ROOT / icon.removeprefix(RAW)
    check(icon.startswith(RAW) and path.is_file(), f"<Icon> isn't a file in this repository: {icon}")
    if path.is_file():
        check(path.read_bytes().startswith(b"\x89PNG\r\n\x1a\n"), f"{path.name} isn't a PNG picture")
check(profile.findtext("Profile", "").strip(), "<Profile> is missing or empty in ca_profile.xml")

settings = template.findall("Config")
check(settings, "the template has no settings")
for setting in settings:
    wrong = ATTRIBUTES ^ set(setting.attrib)
    check(not wrong, f"{setting.get('Name')}: missing or unknown attributes {sorted(wrong)}")
    # The Compose guide's folders. Shared, the app's automatic backups would push out the Compose library's.
    shared = f"{setting.text or setting.get('Default')}/".startswith("/mnt/user/appdata/thingport/")
    check(not shared, f"{setting.get('Name')}: uses the Compose stack's folder")
    if setting.get("Mask") == "true":
        check(not (setting.text or setting.get("Default")), f"{setting.get('Name')}: a secret has a value")

for problem in problems:
    print(f"FAIL: {problem}")
if problems:
    sys.exit(1)
print("ok: the files are complete, and the README names the template's tag")
