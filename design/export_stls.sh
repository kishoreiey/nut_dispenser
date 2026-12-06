#!/bin/sh
set -e
mkdir -p /work/design/stl
for part in housing_and_stand pocket_drum gravity_flap faceplate_sg90 faceplate_nema17 red_cap_ring; do
  echo "Rendering $part.stl ..."
  openscad -o "/work/design/stl/${part}.stl" -D "PART=\"${part}\"" /work/design/nut_dispenser.scad
done
ls -lh /work/design/stl
