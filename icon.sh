set -e
swift icon.swift
mkdir -p AppIcon.iconset
for x in 16 32 128 256 512;do
sips -Z "$x" logo.png --out AppIcon.iconset/icon_${x}x${x}.png >/dev/null
sips -Z "$((x*2))" logo.png --out AppIcon.iconset/icon_${x}x${x}@2x.png >/dev/null
done
iconutil -c icns AppIcon.iconset
