# Origami build entry points. Needs Xcode plus:
#
#   brew install xcodegen create-dmg
#
#   make project   generate Origami.xcodeproj from project.yml
#   make build     build the app            (CONFIGURATION=Debug|Release)
#   make test      run the unit tests
#   make dmg       Release build packaged as build/Origami-<version>.dmg
#   make clean     remove build output and the generated project
#
# Everything works without an Apple account: the default is ad-hoc signing.
# For a signed, notarized DMG see docs/RELEASING.md.

PROJECT       := Origami.xcodeproj
SCHEME        := Origami
CONFIGURATION ?= Debug
DERIVED_DATA  := build/DerivedData

XCODEBUILD := xcodebuild \
	-project $(PROJECT) \
	-scheme $(SCHEME) \
	-derivedDataPath $(DERIVED_DATA)

.PHONY: project build test dmg background clean

project:
	xcodegen generate

build: project
	$(XCODEBUILD) -configuration $(CONFIGURATION) -destination 'generic/platform=macOS' build

test: project
	$(XCODEBUILD) -configuration Debug -destination 'platform=macOS' test

dmg: project
	scripts/build-dmg.sh

# Redraw the DMG background PNGs (needs Python 3 with Pillow).
background:
	python3 scripts/dmg/make-background.py

clean:
	rm -rf build $(PROJECT)
