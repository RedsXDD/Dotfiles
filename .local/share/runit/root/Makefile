.PHONY: all install uninstall clean

TARGET_DIR = /etc/runit/sv
RUN_DIR = /run/runit/service
FOLDERS = auto-cpufreq

all: install

install: $(addprefix $(RUN_DIR)/, $(FOLDERS))

$(RUN_DIR)/%: %
	cp -rv $< $(TARGET_DIR)/
	ln -svf $(TARGET_DIR)/$< $@

uninstall:
	for folder in $(FOLDERS); do \
		unlink $(RUN_DIR)/$$folder 2>/dev/null || true; \
		rm -rf $(TARGET_DIR)/$$folder 2>/dev/null || true; \
	done
