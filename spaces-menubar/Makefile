CC = clang
CFLAGS = -O2 -Wall -Wextra -Wno-unused-parameter -fobjc-arc

all: runtime/spaces-menubar

runtime/spaces-menubar: main.m
	mkdir -p runtime
	$(CC) $(CFLAGS) -framework Cocoa $< -o $@

.PHONY: all
