APP := build/Build/Products/Debug/Meloki.app
# Extra xcodebuild settings, e.g. CODE_SIGNING_ALLOWED=NO in CI (no signing certificate there).
XCODEBUILD_FLAGS ?=

.PHONY: gen build run test clean

gen:
	xcodegen generate --quiet

build: gen
	xcodebuild -project Meloki.xcodeproj -scheme Meloki -configuration Debug -destination "platform=macOS,arch=$(shell uname -m)" -derivedDataPath build -quiet build $(XCODEBUILD_FLAGS)

run: build
	@pkill -x Meloki; for _ in $$(seq 50); do pgrep -x Meloki >/dev/null || break; sleep 0.1; done; \
		if pgrep -x Meloki >/dev/null; then echo "Meloki is still running; quit it and retry." >&2; exit 1; fi
	open -n $(APP)

test:
	swift test

clean:
	rm -rf build .build Meloki.xcodeproj
