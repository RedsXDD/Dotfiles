.POSIX:
PHONY := all
.DEFAULT_GOAL := all
all: defconfig plugins

DEFAULT_CFGFILES := config keybinds unlock_first
DEFAULT_CFGFILES := $(DEFAULT_CFGFILES:%=defaults/%.kdl)
PHONY += defconfig $(DEFAULT_CFGFILES)
defconfig: $(DEFAULT_CFGFILES)
defaults/config.kdl: CMD = --dump-config
defaults/keybinds.kdl: CMD = --dump-keybinds default
defaults/unlock_first.kdl: CMD = --dump-keybinds unlock-first
$(DEFAULT_CFGFILES): defaults/%.kdl:
	@mkdir -p $(@D)
	zellij setup $(CMD) > "$@"

PLUGIN_FILES := zjstatus zjframes zellij-switch zellij-autolock zellij-tabula
PLUGIN_FILES := $(PLUGIN_FILES:%=plugins/%.wasm)
PHONY += plugins $(PLUGIN_FILES)
plugins: $(PLUGIN_FILES)
plugins/zjstatus.wasm: REPO = dj95/zjstatus
plugins/zjframes.wasm: REPO = dj95/zjstatus
plugins/zellij-switch.wasm: REPO = mostafaqanbaryan/zellij-switch
plugins/zellij-autolock.wasm: REPO = fresh2dev/zellij-autolock
plugins/zellij-tabula.wasm: REPO = bezbac/zellij-tabula
$(PLUGIN_FILES): plugins/%.wasm:
	@mkdir -p $(@D)
	curl -fsSL https://github.com/$(REPO)/releases/latest/download/$*.wasm -o "$@"

.PHONY: $(PHONY)
