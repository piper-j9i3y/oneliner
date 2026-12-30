#!/bin/bash

set -e

cd ..

COMPILER="$1"
CFLAGS="-v -mtune=generic -mno-avx -mno-avx2 -mno-fma -O2"

if [ "$COMPILER" = "" ]
then
	COMPILER="cc"
fi

echo "Utilizing compiler: $COMPILER"
echo "Compiler command: $COMPILER <C File> $CFLAGS -o <Binary>"

rm -rf -v build
mkdir -p build

$COMPILER -c main.c $CFLAGS -o build/main.o
$COMPILER -c src/tokenizer.c $CFLAGS -o build/tokenizer.o

cd build
$COMPILER main.o tokenizer.o $CFLAGS -o oneliner

echo "Compilation complete"
