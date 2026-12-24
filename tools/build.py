"""Build an XML place from this project's Rojo layout with Python 3.9+."""
import argparse
import json
from pathlib import Path
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
PLACE = ROOT / "TitledDuckGame.rbxlx"
CLASSES = {".server.lua": "Script", ".client.lua": "LocalScript", ".lua": "ModuleScript"}


def build():
    tree = json.loads((ROOT / "default.project.json").read_text(encoding="utf-8"))["tree"]
    root = ET.Element("roblox", version="4")
    for value in ("null", "nil"):
        ET.SubElement(root, "External").text = value
    sources = {}
    serial = 0

    def item(parent, cls, name):
        nonlocal serial
        serial += 1
        node = ET.SubElement(parent, "Item", {"class": cls, "referent": f"RBX{serial:032X}"})
        props = ET.SubElement(node, "Properties")
        ET.SubElement(props, "string", name="Name").text = name
        return node, props

    def visit(parent, config):
        for name, spec in config.items():
            if name.startswith("$"):
                continue
            node, props = item(parent, spec.get("$className", "Folder"), name)
            for key, value in spec.get("$properties", {}).items():
                if not isinstance(value, bool):
                    raise ValueError(f"Unsupported property type for {key}")
                ET.SubElement(props, "bool", name=key).text = str(value).lower()
            if "$path" in spec:
                folder = ROOT / spec["$path"]
                for path in sorted(folder.glob("*.lua")):
                    suffix = next(ext for ext in CLASSES if path.name.endswith(ext))
                    short = path.name[:-len(suffix)]
                    if short == "init" or (name, short) in sources:
                        raise ValueError(f"Unsupported or duplicate script {path}")
                    sources[name, short] = path.read_text(encoding="utf-8")
                    _, props = item(node, CLASSES[suffix], short)
                    ET.SubElement(props, "ProtectedString", name="Source").text = sources[name, short]
            visit(node, spec)

    visit(root, tree)
    if len(sources) != len(list((ROOT / "src").rglob("*.lua"))):
        raise ValueError("Unmapped Lua source")
    ET.indent(root, space="  ")
    data = ET.tostring(root, encoding="utf-8") + b"\n"
    # Check escaping, source completeness, entry points and unique names after serialization.
    loaded = ET.fromstring(data)
    for folder in loaded.findall(".//Item[@class='Folder']"):
        name = folder.findtext("Properties/string")
        for script in folder.findall("Item"):
            key = (name, script.findtext("Properties/string"))
            assert sources.pop(key) == script.findtext("Properties/ProtectedString")
    assert not sources
    for cls in ("Script", "LocalScript"):
        assert len(loaded.findall(f".//Item[@class='{cls}']")) == 1
    return data


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="fail if the committed place is stale")
    if parser.parse_args().check:
        if PLACE.read_bytes() != build():
            raise SystemExit("Place is stale. Run python3 tools/build.py")
        print("Place matches source.")
    else:
        PLACE.write_bytes(build())
        print(f"Wrote {PLACE.name}")
