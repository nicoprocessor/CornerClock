.PHONY: build run clean

build:
	xcodegen generate
	xcodebuild -project CornerClock.xcodeproj -scheme CornerClock -configuration Release -derivedDataPath build build
	mkdir -p dist
	rm -rf dist/CornerClock.app
	ditto build/Build/Products/Release/CornerClock.app dist/CornerClock.app

run: build
	open dist/CornerClock.app

clean:
	rm -rf build dist CornerClock.xcodeproj
