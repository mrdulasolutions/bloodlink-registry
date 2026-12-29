.PHONY: build test index
build:
	blood check
	blood build --opt 1 -o bloodlink-registry

test: build
	blood test
	./bloodlink-registry check
	./bloodlink-registry search temperature
	./bloodlink-registry inspect examples/usb-label.json
	@set -eu; \
	stage=$$(mktemp -d); \
	cp bloodlink-registry "$$stage/"; \
	cp -r catalog "$$stage/"; \
	cp examples/room-sensor.json "$$stage/"; \
	cd "$$stage"; \
	pin=$$(sha256sum room-sensor.json | cut -d' ' -f1); \
	./bloodlink-registry install room-sensor.json "$$pin"; \
	test "$$(./bloodlink-registry verify room-sensor)" = "$$pin"; \
	./bloodlink-registry export room-sensor out.json; \
	cmp out.json room-sensor.json; \
	printf x >> .local/registry/room-sensor.json; \
	if ./bloodlink-registry verify room-sensor > /dev/null; then exit 1; fi; \
	printf "Tampered installation rejected.\n"

index: build
	./bloodlink-registry index
	./bloodlink-registry check
