# Copyright 2026 The Kubernetes Authors.
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

GIT_TAG ?= $(shell git describe --tags --dirty --always)
RELEASE_BRANCH ?= main

PLATFORMS ?= linux/amd64,linux/arm64,linux/s390x,linux/ppc64le
DOCKER_BUILDX_CMD ?= docker buildx
IMAGE_BUILD_CMD ?= $(DOCKER_BUILDX_CMD) build
IMAGE_BUILD_EXTRA_OPTS ?=

# Images keep the registry path they had in kueue, so existing consumers
# (e.g. hack/dump_cache.sh in kueue) continue to work.
STAGING_IMAGE_REGISTRY := us-central1-docker.pkg.dev/k8s-staging-images/kueue
IMAGE_REGISTRY ?= $(STAGING_IMAGE_REGISTRY)

PROJECT_DIR := $(shell dirname $(abspath $(lastword $(MAKEFILE_LIST))))
TOOLS_DIR := $(PROJECT_DIR)/tools

.PHONY: all
all: help

##@ General

.PHONY: help
help: ## Display this help.
	@awk 'BEGIN {FS = ":.*##"; printf "\nUsage:\n  make \033[36m<target>\033[0m\n"} /^[a-zA-Z_0-9-]+:.*?##/ { printf "  \033[36m%-30s\033[0m %s\n", $$1, $$2 } /^##@/ { printf "\n\033[1m%s\033[0m\n", substr($$0, 5) } ' $(MAKEFILE_LIST)

##@ Debug

# Build an image that can be used with kubectl debug.
# Developers don't need to build this image, as it is available as
# us-central1-docker.pkg.dev/k8s-staging-images/kueue/debug:main
.PHONY: debug-image-build
debug-image-build: ## Build the debug image.
	$(IMAGE_BUILD_CMD) \
		-t $(IMAGE_REGISTRY)/debug:$(GIT_TAG) \
		-t $(IMAGE_REGISTRY)/debug:$(RELEASE_BRANCH) \
		--platform=$(PLATFORMS) \
		$(PUSH) \
		$(IMAGE_BUILD_EXTRA_OPTS) \
		$(TOOLS_DIR)/debug

.PHONY: debug-image-push
debug-image-push: PUSH=--push
debug-image-push: debug-image-build ## Build and push the debug image to the registry.
