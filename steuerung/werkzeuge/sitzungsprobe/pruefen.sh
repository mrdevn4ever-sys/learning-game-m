#!/usr/bin/env bash
# Linux-Diagnose mit Swift 6.2. Nur für einen vertrauenswürdigen Quellstand.
# Die lokale Speicherattrappe prüft keine SwiftData- oder Keychain-Operationen.
set -euo pipefail
source_root="$(realpath "${1:?Pfad zum separaten Produkt-Checkout fehlt}")"
here="$(dirname "$(realpath "$0")")"
build="$(mktemp -d)"
trap 'rm -rf -- "$build"' EXIT
swift build --package-path "$source_root/produkt/Packages" --scratch-path "$build" --target EvidenceKit --jobs 2
swiftc -swift-version 6 -static-stdlib -I "$build/debug/Modules" \
  "$build"/debug/{CoreDomain,ObservationLog,LearningEngine,TaskEngine,EvidenceKit}.build/*.swift.o \
  "$source_root/produkt/App/Chnobel/Phase0Session.swift" \
  "$here/SessionProbe.swift" -o "$build/session-probe"
"$build/session-probe"
