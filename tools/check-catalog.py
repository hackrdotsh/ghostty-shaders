import json
import sys
from pathlib import Path


def no_duplicate_keys(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise ValueError(f"duplicate JSON key: {key}")
        result[key] = value
    return result


catalog_path, shader_root = map(Path, sys.argv[1:])
catalog = json.loads(catalog_path.read_text(), object_pairs_hook=no_duplicate_keys)
shaders = catalog["shaders"]
if "original" in shaders:
    raise SystemExit("'original' is reserved for the baseline")

files = list(shader_root.glob("*/*.glsl"))
by_id = {}
for path in files:
    if path.stem in by_id:
        raise SystemExit(f"duplicate shader basename: {path.stem}")
    by_id[path.stem] = path
if not shaders or set(shaders) != set(by_id):
    raise SystemExit("catalog shader IDs do not match the shader files")

categories = {"backgrounds", "cursors", "displays", "filters"}
for shader_id, metadata in shaders.items():
    if set(("title", "category", "description", "animated")) - set(metadata):
        raise SystemExit(f"missing metadata for {shader_id}")
    if (
        metadata["category"] not in categories
        or by_id[shader_id].parent.name != metadata["category"]
    ):
        raise SystemExit(f"category mismatch for {shader_id}")
    if "trailDelayMs" in metadata:
        delay = metadata["trailDelayMs"]
        if type(delay) is not int or delay < 0:
            raise SystemExit(f"invalid trailDelayMs for {shader_id}")
    if (
        not metadata["title"]
        or not metadata["description"]
        or type(metadata["animated"]) is not bool
    ):
        raise SystemExit(f"invalid metadata for {shader_id}")

stacks = catalog["stacks"]
stack_ids = ["+".join(stack["shaders"]) for stack in stacks]
if len(stack_ids) != len(set(stack_ids)):
    raise SystemExit("expected unique stack IDs")
for stack, stack_id in zip(stacks, stack_ids):
    if not stack["shaders"] or not stack["description"]:
        raise SystemExit(f"missing stack metadata: {stack_id}")
    missing = set(stack["shaders"]) - set(shaders)
    if missing:
        raise SystemExit(f"{stack_id} references unknown shaders: {sorted(missing)}")
