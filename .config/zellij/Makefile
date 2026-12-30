.POSIX:
PHONY := all
.DEFAULT_GOAL := all
all: defconfig plugins
clean:
	${RM}r defaults/ plugins/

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

PLUGIN_REPOS := \
	dj95/zjstatus \
	dj95/zjframes \
	mostafaqanbaryan/zellij-switch \
	fresh2dev/zellij-autolock \
	bezbac/zellij-tabula

define make-plugin-rule
plugins/$(notdir $(1)).wasm: REPO = $(1)
endef

PLUGIN_FILES := $(patsubst %,plugins/%.wasm,$(notdir $(PLUGIN_REPOS)))
PHONY += plugins _plugins $(PLUGIN_FILES)
_plugins:
	@rm -rf ./plugins
plugins: _plugins $(PLUGIN_FILES)

$(foreach repo,$(PLUGIN_REPOS),$(eval $(call make-plugin-rule,$(repo))))
plugins/zjframes.wasm: REPO = dj95/zjstatus
$(PLUGIN_FILES): plugins/%.wasm:
	@mkdir -p $(@D)
	curl -fsSL https://github.com/$(REPO)/releases/latest/download/$*.wasm -o "$@"

.PHONY: $(PHONY)
