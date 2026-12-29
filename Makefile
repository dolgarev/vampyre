IMAGE ?= vampyre-gnat
DOCKER ?= docker
HOST_UID := $(shell id -u)
HOST_GID := $(shell id -g)

DOCKER_RUN = $(DOCKER) run --rm \
	--user $(HOST_UID):$(HOST_GID) \
	-e HOME=/tmp \
	-v "$(CURDIR)":/src \
	-w /src \
	$(IMAGE)

.PHONY: build image test clean

image:
	$(DOCKER) build -t $(IMAGE) .

build: image
	mkdir -p obj bin
	$(DOCKER_RUN) gprbuild -P vampyre.gpr

test: image
	mkdir -p obj bin
	$(DOCKER_RUN) bash -c 'set -e; gprbuild -P tests/tests.gpr; for test_bin in bin/test_*; do echo "Running $$test_bin"; "$$test_bin"; done'

clean:
	rm -rf obj bin
