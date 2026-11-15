CC = cc
CFLAGS = -O2 -std=c11 -Wall -Wextra -Werror
JSON_CFLAGS := $(shell pkg-config --cflags json-c)
JSON_LIB := $(shell pkg-config --variable=libdir json-c)/libjson-c.a

.PHONY: all
all: runtime/order-spaces

runtime/order-spaces: order-spaces.c Makefile
	@mkdir -p runtime
	$(CC) $(CFLAGS) $(JSON_CFLAGS) $< $(JSON_LIB) -o $@.tmp
	mv $@.tmp $@
