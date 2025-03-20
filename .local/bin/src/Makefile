CC=gcc
CWARNOPTIMIZEDFLAGS=-O3 -Wuninitialized -Wshadow -Wunreachable-code -Wduplicated-cond
CWARNFLAGS=-Werror -Wall -Wextra -Wpedantic -Wconversion -Wstrict-prototypes -Wundef -Wcast-qual -Wpointer-arith -Wcast-align -Wformat=2 -Wstrict-aliasing $(CWARNOPTIMIZEDFLAGS)
CBASEFLAGS=$(CWARNFLAGS) -std=c99 -Wl,-z,relro,-z,now -fstack-protector
CFLAGS=$(CBASEFLAGS) -ggdb -DDEBUG

BINS=$(wildcard ./*.c)
BIN=$(patsubst ./%.c, %, $(BINS))

all: $(BIN)

release: CFLAGS=$(CBASEFLAGS) -g0 -s -finline-functions -funroll-loops
release: clean $(BIN)

%: %.c
	$(CC) $(CFLAGS) $< -o $@

clean:
	rm -rf $(BIN) ../file_mng/mf ../not_path/gemmath

install: release
	mv -f mf ../file_mng/mf
	mv -f gemmath ../not_path/gemmath
