%option noyywrap nodefault yylineno

%{
#include <ctype.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

struct ref {
    struct ref *next;
    char *filename;
    int flags;
    int lineno;
};

struct symbol {
    char *name;
    struct ref *reflist;
    struct symbol *next; /* NUEVO: Para encadenar símbolos en caso de colisión */
};

#define NHASH 5
struct symbol *symtab[NHASH]; /* CAMBIO: Ahora es un array de punteros */

struct symbol *lookup(char*);
void addref(int, char*, char*, int);
void printrefs();

char *curfilename;
%}

%%

a | an | and | are | as | at | be | but | for | in | is | it | of | on | or | that | the | this | to ;

[a-zA-Z]+(\'(s|t))?   { addref(yylineno, curfilename, yytext, 0); }

.|\n

%%

static unsigned symhash(char *sym)
{
    unsigned int hash = 0;
    unsigned c;
    while((c = *sym++))
        hash = hash * 9 ^ tolower(c);
    return hash;
}

struct symbol *lookup(char *sym)
{
    unsigned int h = symhash(sym) % NHASH;
    struct symbol *sp = symtab[h];

    /* PRÁCTICA EJ 3: Recorremos la lista ligada en esta posición del hash */
    while(sp) {
        if(sp->name && !strcasecmp(sp->name, sym))
            return sp;
        sp = sp->next;
    }

    /* Si no se encuentra, creamos un nuevo símbolo dinámicamente */
    sp = malloc(sizeof(struct symbol));
    if(!sp) { fprintf(stderr, "out of memory\n"); abort(); }

    sp->name = strdup(sym);
    sp->reflist = 0;
    sp->next = symtab[h]; /* Lo insertamos al principio de la cadena */
    symtab[h] = sp;
    return sp;
}

void addref(int lineno, char *filename, char *word, int flags)
{
    struct symbol *sp = lookup(word);

    if(sp->reflist && sp->reflist->lineno == lineno &&
       sp->reflist->filename == filename)
        return;

    struct ref *r = malloc(sizeof(struct ref));
    if(!r) { fprintf(stderr, "out of memory\n"); abort(); }

    r->next = sp->reflist;
    r->filename = filename;
    r->lineno = lineno;
    r->flags = flags;
    sp->reflist = r;
}

void printrefs()
{
    int i;
    struct symbol *sp;

    for(i = 0; i < NHASH; i++) {
        sp = symtab[i];
        /* Recorremos cada cadena de la tabla */
        while(sp) {
            printf("%10s", sp->name);
            struct ref *rp = sp->reflist;
            while(rp) {
                printf(" %s:%d", rp->filename, rp->lineno);
                rp = rp->next;
            }
            printf("\n");
            sp = sp->next;
        }
    }
}

int main(int argc, char **argv)
{
    int i;
    if(argc < 2) {
        curfilename = "(stdin)";
        yylineno = 1;
        yylex();
    } else {
        for(i = 1; i < argc; i++) {
            FILE *f = fopen(argv[i], "r");
            if(!f) { perror(argv[i]); return 1; }
            curfilename = argv[i];
            yyrestart(f);
            yylineno = 1;
            yylex();
            fclose(f);
        }
    }
    printrefs();
    return 0;
}
