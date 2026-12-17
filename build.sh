#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

app=.build/Dakota.app
sources=(Sources/App/*.swift Sources/Rendering/*.swift Sources/Simulation/*.swift)
compiler=(swiftc -target "$(uname -m)-apple-macosx13.0" -O)
mkdir -p "$app/Contents/"{MacOS,Resources} .build/Dakota.iconset
cp Info.plist "$app/Contents/"
ditto Resources/Ambience "$app/Contents/Resources/Ambience"

# Keep the simulation checks and icon generator out of the installed app.
"${compiler[@]}" "${sources[@]}" Tests/*.swift -o .build/DakotaChecks
.build/DakotaChecks
iconutil -c icns .build/Dakota.iconset -o "$app/Contents/Resources/Dakota.icns"
"${compiler[@]}" "${sources[@]}" Sources/main.swift -o "$app/Contents/MacOS/Dakota"
codesign --force --sign - "$app"
codesign --verify --strict "$app"
