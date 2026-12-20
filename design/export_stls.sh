#!/bin/sh
set -e
mkdir -p /work/design/stl
PARTS="${1:-drum_housing_front drum_housing_rear drum_housing top_funnel stand_leg stand_base pocket_drum gravity_flap faceplate_sg90 faceplate_nema17 red_cap_ring}"
for part in $PARTS; do
  echo "Rendering $part.stl ..."
  openscad -o "/work/design/stl/${part}.stl" -D "PART=\"${part}\"" /work/design/nut_dispenser.scad
done
ls -lh /work/design/stl
