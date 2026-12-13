set -e
bash icon.sh
python3 build.py
sed -i '' "s/'资产负债率','经营现金流','净资产收益率'/'资产负债率','经营现金','加权 ROE'/g" index.html
d=FinScope.app/Contents
mkdir -p "$d"/{MacOS,Resources}
cp index.html "$d/Resources"
cat > "$d/Info.plist" <<'END'
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>local.research.FinScope.A2trial</string>
<key>CFBundleName</key><string>FinScope</string>
<key>CFBundleExecutable</key><string>FinScope</string>
<key>CFBundleIconFile</key><string>AppIcon</string>
<key>CFBundleShortVersionString</key><string>0.2.2</string>
<key>CFBundleVersion</key><string>22</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
END
swiftc -target arm64-apple-macosx13.0 main.swift -o "$d/MacOS/FinScope"
cp AppIcon.icns "$d/Resources/"
xattr -d com.apple.FinderInfo FinScope.app 2>/dev/null || true
codesign --force -s - FinScope.app
codesign --verify --strict FinScope.app
echo "Built FinScope.app"
