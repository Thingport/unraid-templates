"""Checks what installing the template can't show: its fields, and that the README names the same version."""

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
version = re.fullmatch(r"ghcr\.io/thingport/thingport:((\d+)\.\d+\.\d+)", image)
check(version, f"<Repository> isn't pinned to an exact version: {image}")
if version:
    check(f"`{version[1]}` (default)" in (ROOT / "README.md").read_text(), f"the README doesn't name {version[1]}")
    tags = [branch.findtext("Tag") for branch in template.findall("Branch")]
    check(tags == [version[2]], f"the other tag should be {version[2]}, not {tags}")

for name in ("Name", "Overview", "Support", "Project", "Category", "Icon", "WebUI"):
    check(template.findtext(name, "").strip(), f"<{name}> is missing or empty")
check(profile.findtext("Profile", "").strip(), "<Profile> is missing or empty in ca_profile.xml")

settings = template.findall("Config")
check(settings, "the template has no settings")
for setting in settings:
    wrong = ATTRIBUTES ^ set(setting.attrib)
    check(not wrong, f"{setting.get('Name')}: missing or unknown attributes {sorted(wrong)}")
    if setting.get("Mask") == "true":
        check(not (setting.text or setting.get("Default")), f"{setting.get('Name')}: a secret has a value")

for problem in problems:
    print(f"FAIL: {problem}")
if problems:
    sys.exit(1)
print("ok: the files are complete, and the README names the template's version")
