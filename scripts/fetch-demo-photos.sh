#!/usr/bin/env bash
# Downloads the stock photos used by demo mode (Unsplash, free to use under the
# Unsplash License) into the asset catalog. The app draws placeholders for any
# photo that's missing, so this is optional but makes the demo look real.
#
# Usage: ./scripts/fetch-demo-photos.sh
set -euo pipefail
cd "$(dirname "$0")/.."
ASSETS="Luna/Assets.xcassets/DemoPhotos"
mkdir -p "$ASSETS"
cat > "$ASSETS/Contents.json" <<'JSON'
{ "info" : { "author" : "xcode", "version" : 1 } }
JSON

# name | Unsplash photo id | what it should show
PHOTOS=(
  "demo_match_w1|1494790108377-be9c29b29330|woman, late 20s, smiling portrait"
  "demo_match_w2|1534528741775-53994a69daeb|woman, around 30, portrait"
  "demo_match_w3|1517841905240-472988babdf9|woman, late 20s, portrait"
  "demo_match_m1|1500648767791-00dcc994a43e|man, around 30, portrait"
  "demo_match_m2|1507003211169-0a1dd7228f2d|man, late 20s, portrait"
  "demo_match_m3|1506794778202-cad84cf45f1d|man, early 30s, portrait"
  "demo_user_w1|1438761681033-6461ffad8d80|woman, portrait (the demo user)"
  "demo_user_w2|1544005313-94ddf0286df2|woman, portrait (the demo user)"
  "demo_user_w3|1524504388940-b1c1722653e1|woman, portrait (the demo user)"
  "demo_user_m1|1539571696357-5a69c17a67c6|man, portrait (the demo user)"
  "demo_user_m2|1492562080023-ab3db95bfbce|man, portrait (the demo user)"
  "demo_user_m3|1519085360753-af0119f7cbe7|man, portrait (the demo user)"
  "demo_user_n1|1495474472287-4d71bcdd2085|lifestyle: coffee cup"
  "demo_user_n2|1551632811-561732d1e306|lifestyle: hiking trail"
  "demo_user_n3|1543466835-00a7907e9de1|lifestyle: dog"
)

failed=0
for entry in "${PHOTOS[@]}"; do
  IFS='|' read -r name id desc <<< "$entry"
  dir="$ASSETS/$name.imageset"
  mkdir -p "$dir"
  url="https://images.unsplash.com/photo-$id?w=800&h=1000&fit=crop&crop=faces&q=80&fm=jpg"
  if curl -fsSL "$url" -o "$dir/$name.jpg"; then
    echo "ok    $name ($desc)"
  else
    echo "FAIL  $name ($desc): $url" >&2
    rm -f "$dir/$name.jpg"
    failed=1
  fi
  cat > "$dir/Contents.json" <<JSON
{
  "images" : [ { "filename" : "$name.jpg", "idiom" : "universal" } ],
  "info" : { "author" : "xcode", "version" : 1 }
}
JSON
done
exit $failed
