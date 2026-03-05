# Ejercicios Capítulo 2 – Flex

Repositorio con la implementación de los ejercicios del capítulo 2 del libro *Flex & Bison*.

## Ejercicio 1

Procesamiento de archivos `#include`.

Compilación:

```
flex Ejrcicio1.l
gcc lex.yy.c -o analizador
./analizador entrada.txt
```

## Ejercicio 2

Programa de concordancia modificado para ignorar mayúsculas/minúsculas.

Compilación:

```
flex Ejercicio2.l
gcc lex.yy.c -lfl -o concordancia2
./concordancia2 prueba.txt
```

## Ejercicio 3

Implementación de tabla hash dinámica usando **chaining** para evitar `symbol table overflow`.

Compilación:

```
flex Chaining.l
gcc lex.yy.c -lfl -o ej3_prueba
./ej3_prueba prueba.txt
```
