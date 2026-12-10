#!/usr/bin/env sh
# Cozy Hearth - Modrinth download helper.
# Resolves every mod slug in MODLIST.md against the Modrinth API,
# picks the newest release for Minecraft 26.3 on Fabric and downloads it
# into ./mods. Requires curl (or wget) and python3.

set -eu

GAME_VERSION="26.3"
LOADER="fabric"
OUT_DIR="${1:-mods}"

mkdir -p "$OUT_DIR"

resolve_slug() {
    slug="$1"
    json=$(curl -fsSL "https://api.modrinth.com/v2/project/$slug/version?game_versions=%5B%22$GAME_VERSION%22%5D&loaders=%5B%22$LOADER%22%5D" || true)
    if [ -z "$json" ] || [ "$json" = "[]" ]; then
        echo "SKIP $slug (no $GAME_VERSION/$LOADER build found on Modrinth)"
        return 1
    fi
    # Pick the first entry (newest) and its primary file.
    echo "$json" | python3 -c '
import json, sys
data = json.load(sys.stdin)
for v in data:
    for f in v.get("files", []):
        if f.get("primary"):
            print(f["filename"])
            print(f["url"])
            sys.exit(0)
print("NONE")
' | {
        read -r filename
        read -r url
        [ -n "$url" ] && [ "$url" != "NONE" ] || return 1
        if [ -f "$OUT_DIR/$filename" ]; then
            echo "OK    $slug (already downloaded: $filename)"
        else
            curl -fsSL -o "$OUT_DIR/$filename" "$url"
            echo "OK    $slug -> $filename"
        fi
    }
}

# Built-in companion mod is already in the built jar, not on Modrinth.
slugs="
fabric-api
indium
architectury-api
mca-reborn
ctoverhaul-village
structory
towns-and-towers
farmers-delight-refabricated
extra-delight
croptopia
pams-harvestcraft-2-refabricated
brewin-and-chewin
atmospheric-brewing
villager-delight
simple-farming
ecologics
chipped
moonlight-lib
supplementaries
handcrafted
macaws-doors
macaws-windows
macaws-fences-and-walls
macaws-roofs
macaws-trapdoors
macaws-bridges
macaws-paths-and-pavings
macaws-furniture
macaws-lights-and-lamps
macaws-paintings
macaws-tweakable-blocks
rechiseled
another-furniture
adorn
comforts
waystones-fabric
balm-fabric
framed-blocks
effortless-building
building-gadgets-2
charm-of-undying
terrablender-fabric
regions-unexplored
biomes-o-plenty
wilder-wild
serene-seasons-fabric
snowy-spirit
naturalist
critters-and-companions
jade
appleskin
roughly-enough-items
emi
inventory-profiles-next
libipn
mouse-tweaks
tooltipfix
zoomify
better-advancements
sodium
lithium
ferrite-core
modernfix
entityculling
dynamic-fps
badoptimizations
noisium
enhanced-block-entities
moreculling
immediatelyfast
krypton
sound-physics-remastered
"

ok=0
skip=0
for slug in $slugs; do
    if resolve_slug "$slug"; then
        ok=$((ok + 1))
    else
        skip=$((skip + 1))
    fi
done

echo ""
echo "Downloaded: $ok mod files into $OUT_DIR/"
echo "Skipped (no matching 26.3 Fabric build or slug changed): $skip"
echo "Copy the built cozyhearth jar into $OUT_DIR/ too."
