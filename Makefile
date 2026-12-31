# blood_vector: native vector graphics editor & CLI in Blood (port of VectorCraft)
.DEFAULT_GOAL := help
BLOOD    ?= $(HOME)/.local/blood/blood
export PATH := $(dir $(BLOOD)):$(PATH)
ifeq ($(shell command -v clang >/dev/null 2>&1 || echo no),no)
  ifneq ($(wildcard $(HOME)/.local/blood-ui/bin/ui-clang),)
    export BLOOD_CC ?= $(HOME)/.local/blood-ui/bin/ui-clang
  endif
endif

include lib.mk

NAME     := hvector
PROGRAM  := $(CURDIR)/target/$(NAME)
BIN      := $(or $(PATH_BIN),$(HOME)/hero/bin)
UI_HOME  ?= $(HOME)/.local/blood-ui
M        ?=
OWN_LIBS := $(addprefix lib/,$(shell cat lib.own))
OWN      := $(OWN_LIBS) app

.PHONY: help build install check lint test snap docs-check docs-build run push

help: ## Show available targets
	@echo "$(NAME): $$(sed -n 's/^description *= *"\(.*\)"/\1/p' hero_repo.toml | head -1)"
	@awk 'BEGIN {FS = ":.*## "} \
	  /^##@ / {printf "\n%s\n", substr($$0, 5)} \
	  /^[a-z][a-z0-9-]*:.*## / {printf "  make %-17s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

##@ Build
build: libs ## Build the native Blood Vector binary (hvector)
	@[ -e package.lock ] || $(BLOOD) pkg lock
	@mkdir -p target
	@$(BLOOD_LIB)/scripts/build_window.py hvector.main $(PROGRAM).new && mv -f $(PROGRAM).new $(PROGRAM)

install: build ## Build and install hvector into ~/hero/bin
	@mkdir -p $(BIN)
	@cp $(PROGRAM) $(BIN)/$(NAME).new && mv -f $(BIN)/$(NAME).new $(BIN)/$(NAME)

##@ Check and test
lint: libs ## Lint all own libraries and the app
	@for p in $(OWN); do $(BLOOD) lint $$p || exit 1; done

test: libs ## Run unit tests and hostless UI harness tests
	@for p in $(OWN_LIBS); do $(BLOOD) test --guard $$p || exit 1; done
	@if [ "$$(uname -s)" = Darwin ]; then \
	  $(BLOOD) test --guard app; \
	else \
	  $(MAKE) --no-print-directory build && \
	  (cd "target/window-$$(sed -n 's/.*toolchain: *"\([^"]*\)".*/\1/p' workspace.blood)" && $(BLOOD) test --guard hvector); \
	fi

check: libs ## Type-check, lint, and test all packages
	@$(BLOOD) --all-errors check
	@$(MAKE) --no-print-directory lint
	@$(MAKE) --no-print-directory test

##@ Visual & Docs
snap: build ## Capture headless PNG screenshots of key editor scenes
	@mkdir -p target/snaps
	@for s in empty canvas shapes dark; do \
	  th=light; if [ "$$s" = "dark" ]; then th=dark; fi; \
	  $(wildcard $(UI_HOME)/bin/ui-run) $(PROGRAM) --scene $$s --theme $$th --size 1280x800 --snap target/snaps/$${s}.png || exit 1; \
	done
	@$(wildcard $(UI_HOME)/bin/ui-run) $(PROGRAM) --scene canvas --theme dark --size 1280x800 --snap target/snaps/canvas_dark.png
	@python3 -c 'import pathlib, struct; files = ["target/snaps/empty.png", "target/snaps/canvas.png", "target/snaps/shapes.png", "target/snaps/dark.png", "target/snaps/canvas_dark.png"]; bad = [f for f in files if not pathlib.Path(f).read_bytes().startswith(b"\x89PNG\r\n\x1a\n") or len(pathlib.Path(f).read_bytes()) <= 2048 or struct.unpack(">II", pathlib.Path(f).read_bytes()[16:24])[0] < 1280]; assert not bad, f"invalid pngs: {bad}"; print(f"OK: verified {len(files)} PNG captures in target/snaps/")'

docs-check: ## Validate manual chapter ordering with hdocs
	@hdocs check docs/blood_vector_manual

docs-build: ## Strictly build the manual with hdocs
	@hdocs build docs/blood_vector_manual --strict

##@ Run
run: build ## Build and launch Blood Vector
	@exec $(wildcard $(UI_HOME)/bin/ui-run) $(PROGRAM)

##@ Repo
push: check libs-pushed ## Commit and push via lab
	@lab repo push . -m "$(or $(M),Update blood_vector)"
