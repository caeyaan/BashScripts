#!/usr/bin/env bash

# C project maker
# This program automatically sets up a new C project for ya
# inspired by `c3c init`

set -euo pipefail

name="${1:?usage: cinit <project-name>}"

if [ -e "$name" ]; then
    echo "error: '$name' already exists" >&2
    exit 1
fi

mkdir -p "$name"/{src,include,build}
cd "$name"

cat >src/main.c <<'EOF'
#include <stdio.h>

void main()
{
    puts("Hello there! :D");
}
EOF

cat >Makefile <<'EOF'
CC ?= cc
CFLAGS ?= -std=c23 -Wall -Wextra -Wno-unused-parameter
SRC := $(wildcard src/*.c)
BIN := build/app

.PHONY: all run clean

all: $(BIN)

$(BIN): $(SRC) | build
	$(CC) $(CFLAGS) -o $@ $(SRC)

build:
	mkdir -p build

run: $(BIN)
	./$(BIN)

clean:
	rm -rf build
EOF
sed -i "s|build/app|build/$name|" Makefile

touch LICENSE

printf 'build/\n*.o\n' >.gitignore
printf '# %s\n\nBuild with `make`, run with `make run`.\n' "$name" >README.md

echo 'Project created correctly, I think :D'
