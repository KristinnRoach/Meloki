MELOKI_APP := build/Build/Products/Debug/Meloki.app
QUICKKEYZ_APP := build/Build/Products/Debug/QuickKeyz.app
# Extra xcodebuild settings, e.g. CODE_SIGNING_ALLOWED=NO in CI (no signing certificate there).
XCODEBUILD_FLAGS ?=
ARCH := $(shell uname -m)

.PHONY: gen build build-meloki build-quickkeyz run run-meloki run-quickkeyz test clean
.NOTPARALLEL:

gen:
	xcodegen generate --quiet

build: build-meloki build-quickkeyz

build-meloki: gen
	xcodebuild -project Meloki.xcodeproj -scheme Meloki -configuration Debug -destination "platform=macOS,arch=$(ARCH)" -derivedDataPath build -quiet build $(XCODEBUILD_FLAGS)

build-quickkeyz: gen
	xcodebuild -project Meloki.xcodeproj -scheme QuickKeyz -configuration Debug -destination "platform=macOS,arch=$(ARCH)" -derivedDataPath build -quiet build $(XCODEBUILD_FLAGS)

run: run-meloki

run-meloki: build-meloki
	@pkill -x Meloki; for _ in $$(seq 50); do pgrep -x Meloki >/dev/null || break; sleep 0.1; done; \
		if pgrep -x Meloki >/dev/null; then echo "Meloki is still running; quit it and retry." >&2; exit 1; fi
	open -n $(MELOKI_APP)

run-quickkeyz: build-quickkeyz
	@pkill -x QuickKeyz; for _ in $$(seq 50); do pgrep -x QuickKeyz >/dev/null || break; sleep 0.1; done; \
		if pgrep -x QuickKeyz >/dev/null; then echo "QuickKeyz is still running; quit it and retry." >&2; exit 1; fi
	open -n $(QUICKKEYZ_APP)

test:
	swift test

clean:
	rm -rf build .build Meloki.xcodeproj
