CC=gcc
CBASEFLAGS=-std=c99 -O3 -Wl,-z,relro,-z,now -fstack-protector -Werror -Wall -Wextra -Wpedantic -Wconversion -Wstrict-prototypes -Wshadow -Wundef -Wcast-qual -Wpointer-arith -Wcast-align -Wformat=2 -Wuninitialized -Wstrict-aliasing
CFLAGS=$(CBASEFLAGS) -ggdb -fsanitize=address -DDEBUG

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
