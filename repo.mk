# blood_vector: headless binary RPC backend + CLI (`hvector`, server/) and native GPU PoraUI window (`hvector_ui`, ui/).
NAME     = hvector
CONTRACT = blood_vector
DIR      = server
PKG      = vector_server
UI_HOME ?= $(if $(wildcard $(HOME)/.local/blood-ui-0.0.29),$(HOME)/.local/blood-ui-0.0.29,$(HOME)/.local/blood-ui)
OWN_LIBS := $(addprefix lib/,$(shell cat lib.own))

##@ Desktop Window (ui/)
.PHONY: ui app install-ui ui-run run-ui test-libs test-server test-app snap docs-check docs-build
ui: libs ## Build the native GPU desktop window in target/hvector_ui
	@mkdir -p target
	@$(BLOOD_LIB)/scripts/build_window.py hvector_ui.main target/hvector_ui.new && mv -f target/hvector_ui.new target/hvector_ui

# The build farm runs `release` and then `app`, collecting target/hvector and target/hvector_ui.
app: ui

install-ui: ui ## Build and install hvector_ui into ~/hero/bin
	@mkdir -p $(BIN) && cp target/hvector_ui $(BIN)/hvector_ui.new && mv -f $(BIN)/hvector_ui.new $(BIN)/hvector_ui

# `make install` builds and installs both hvector (backend) and hvector_ui (frontend).
install: install-ui

ui-run: ui ## Launch the desktop Blood Vector window
	@exec $(wildcard $(UI_HOME)/bin/ui-run) target/hvector_ui

# `make run` builds and installs both front and back, restarts the backend, and opens the UI window.
run: run-ui
run-ui: install ## Build front & back, restart hvector, and open hvector_ui
	@$(BIN)/$(NAME) --restart || true
	@exec $(wildcard $(UI_HOME)/bin/ui-run) $(BIN)/hvector_ui

##@ Verification & Docs
test-libs: libs ## Run unit tests for all lib/vec_* libraries
	@$(BLOOD) test --guard $(OWN_LIBS)

test-server: gen ## Run unit tests for the headless OSchema RPC server
	@$(BLOOD) test --guard server

test-app: ui ## Run hostless PoraUI harness tests for hvector_ui
	@if [ "$$(uname -s)" = Darwin ]; then $(BLOOD) test --guard ui; \
	else cd "target/window-$$(sed -n 's/.*toolchain: *"\([^"]*\)".*/\1/p' workspace.blood)" && $(BLOOD) test --guard ui; fi

snap: ui ## Capture headless full-resolution GPU-textured PNG screenshots of key editor scenes
	@mkdir -p target/snaps
	@for s in canvas menu color fx_panel mandala shapes layers export_modal open_modal empty; do \
	  for th in dark light; do echo "$$s $$th"; done; \
	done | xargs -P 4 -L 1 sh -c '$(wildcard $(UI_HOME)/bin/ui-run) target/hvector_ui --scene $$0 --theme $$1 --size 1280x820 --snap target/snaps/$${0}_$$1.png'
	@python3 -c 'import pathlib, struct; files = [f"target/snaps/{s}_{t}.png" for s in ("canvas","menu","color","fx_panel","mandala","shapes","layers","export_modal","open_modal","empty") for t in ("dark","light")]; bad = [f for f in files if not pathlib.Path(f).read_bytes().startswith(b"\x89PNG\r\n\x1a\n") or len(pathlib.Path(f).read_bytes()) <= 2048 or struct.unpack(">II", pathlib.Path(f).read_bytes()[16:24])[0] < 1280]; assert not bad, f"invalid pngs: {bad}"; print(f"OK: verified {len(files)} PNG captures in target/snaps/")'

docs-check: ## Validate manual chapter ordering with hdocs
	@hdocs check docs/blood_vector_manual

docs-build: ## Strictly build the manual with hdocs
	@hdocs build docs/blood_vector_manual --strict
