APP := build/Build/Products/Debug/Meloki.app

.PHONY: gen build run test clean

gen:
	xcodegen generate --quiet

build: gen
	xcodebuild -project Meloki.xcodeproj -scheme Meloki -configuration Debug -destination "platform=macOS,arch=$(shell uname -m)" -derivedDataPath build -quiet build

run: build
	@pkill -x Meloki || true
	open $(APP)

test:
	swift test

clean:
	rm -rf build .build Meloki.xcodeproj
