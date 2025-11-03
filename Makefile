main: main.o
	ld main.o -o main -L${LIBRARY_PATH} -lc -lraylib

main.o: main.asm
	fasm main.asm
