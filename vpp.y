%define api.prefix {VPP}
%define api.token.prefix {VPP}
%define api.header.include {"vpp_bison.h"}
%define api.pure full
%define locations

%code requires {
	#include <gio/gio.h>
        #include "../../src/parse/bison/errhandle.h"
	typedef void * vppscan_t;

#define DELTA 0.0001

#define INTEGER 0
#define REAL 1
#define STRING 3
#define QUOTED_STRING 98
#define NMBR 99

#define ADD 4
#define SUB 5
#define MULT 6
#define DIV 7
#define MOD 8
#define EQ 9
#define NEQ 10
#define CASEEQ 11
#define CASENEQ 12
#define AND 13
#define OR 14
#define LT 15
#define LEQ 16
#define GT 17
#define GEQ 18
#define BITAND 19
#define BITOR 20
#define BITXOR 21
#define BITXNOR 22
#define SHIFTR 23
#define SHIFTL 24

#define UPLUS 25
#define UMINUS 26
#define UNOT 27
#define UTILDA 28
#define UAND 29
#define UNAND 30
#define UNOR 31
#define UPIPE 32
#define UCARAT 33
#define UXNOR 34

#define TRINARY 35

#define ID_SINGLE_EXPR 36
#define ID_DOUBLE_EXPR 37
#define CONCATENATION 38
#define MULTIPLE_CONCATENATION 39
#define FUNCTION 40

#define MINTYPMAX 41
#define POWER 42
#define LOG2 43
#define ROUND 44
#define CEIL 45
#define FLOOR 46
#define MAX 47
#define MIN 48
#define ABS 49
#define STOI 50
#define ITOS 51
#define SUBSTR 52
#define SYSTEM 53
#define EVEN 54
#define ODD 55

#define IDENT_REF_IDENT 0
#define IDENT_REF_ONE_EXPR 1
#define IDENT_REF_TWO_EXPR 2
#define IDENT_REF_CONCAT 3

#define STMT_BLOCKING 0
#define STMT_NON_BLOCKING 1
#define STMT_IF 2
#define STMT_CASE 3
#define STMT_CASEZ 4
#define STMT_CASEX 5
#define STMT_FOREVER 6
#define STMT_REPEAT 7
#define STMT_WHILE 8
#define STMT_FOR 9
#define STMT_WAIT 10
#define STMT_EVENT_TRIGGER 11
}

%{
/* Copyright (C) 1996 Himanshu M. Thaker

This file is part of vpp.

Vpp is distributed in the hope that it will be useful,
but without any warranty.  No author or distributor
accepts responsibility to anyone for the consequences of using it
or for whether it serves any particular purpose or works at all,
unless he says so in writing.

Everyone is granted permission to copy, modify and redistribute
vpp, but only under the conditions described in the
document "vpp copying permission notice".   An exact copy
of the document is supposed to have been given to you along with
vpp so that you can know how you may redistribute it all.
It should be in a file named COPYING.  Among other things, the
copyright notice and this notice must be preserved on all copies.  */

/*
 * $Header: /home/cvspsrv/cvsroot/eda/vbpp/vpp.y,v 1.4 2002/01/28 10:04:43 jching Exp $
 * Program :
 * Author : Himanshu M. Thaker
 * Date : Apr. 18, 1995
 * Description :
 * $Log: vpp.y,v $
 * Revision 1.4  2002/01/28 10:04:43  jching
 * Stop parsing after 100 parse errors.
 *
 * Revision 1.3  2002/01/27 09:51:25  jching
 * Do not output comment starters.  That is done in lexor.
 *
 * Revision 1.2  2001/01/25 07:38:03  jching
 * Return non-zero when parsing error detected.
 *
 * Revision 1.1.1.1  2000/02/21 04:05:37  ahvezda
 * Import of vbpp
 *
 * Revision 1.8  1996/07/18  02:53:03  hmthaker
 * Initial revision
 *
 * Revision 1.7  1995/04/23  17:18:12  hemi
 * All features except string handling.
 */

#define yytext VPPtext
#include <stdio.h>
#include "./common.h"
#include "./yacc_stuff.h"
#include "./proto.h"


char ttid[MAXNAME];
var_list *head_table = NULL;
var_values *head_variable_list = NULL;
gen_ll *cstack = NULL;
extern gen_ll_mgr *code_pointer;
int loop_struct_count = 0;
int yyerror_count;

varp *vp1;

%}

%param {vppscan_t scanner}
%param {errHandle *eh}
%param {GOutputStream *g_stream}

%union {
    int   ival;			/* integer value */
    char  *cp;			/* character pointer */
    expr  *ep;			/* expression pointer */
    varp  *vp;			/* variable identifier pointer */
}

%printer { g_output_stream_printf(g_stream, NULL, NULL, NULL, "'%c'", $$); } <*>

%code provides {	
	#define YY_DECL \
	int VPPlex(VPPSTYPE *yylval, VPPLTYPE *yylloc, vppscan_t scanner, errHandle *eh, GOutputStream *g_stream)
	YY_DECL;
	void VPPerror(VPPLTYPE *yylloc, vppscan_t scanner, errHandle *eh, GOutputStream *g_stream, const char *msg);
}


%token TTIF
%token TTIFDEF
%token TTIFNDEF
%token TTELSE
%token TTENDIF
%token TTFOR
%token TTENDFOR
%token TTLET
%token TTWHILE
%token TTENDWHILE
%token TTSWITCH
%token TTCASE
%token TTDEFAULT
%token TTBREAKSW
%token TTENDSWITCH
%token TTID
%token TTNUM
%token TTREALNUM
%token TTQS
%token TTNAME
%token TTWHITE
%token TTL_EQ
%token TTL_NEQ
%token TTL_AND
%token TTL_OR
%token TTL_LEQ
%token TTL_SHIFTR
%token TTL_SHIFTL
%token TT_POWER
%token TT_UNKNOWN
%token TTLOG2
%token TTROUND
%token TTCEIL
%token TTFLOOR
%token TTEVEN
%token TTODD
%token TTMAX
%token TTMIN
%token TTABS
%token TTSTOI
%token TTITOS
%token TTSUBSTR
%token TTSYSTEM
%token TTCOMMENT
%token TTCOMMENT2

%nonassoc '<' '>'
%left TTL_EQ TTL_GEQ TTL_LEQ TTL_NEQ
%left TTL_OR
%left TTL_AND
%left TTL_XNOR
%left TTL_NAND
%left TTL_NOR
%left TTL_XOR
%left '+' '-'
%left '*' '/' '%'
%left TT_POWER
%left TTL_SHIFTL TTL_SHIFTR
%left '|' '&' '^'
%left '(' ')'
%right  '~' '!'
%right UNARY

%type <ep> expression primary
%type <cp> identifier

%%
source_text : %empty /* empty */
	| source_text if_declaration
	| source_text ifdef_declaration
	| source_text ifndef_declaration
	| source_text else_declaration
	| source_text endif_declaration
	| source_text for_declaration
	| source_text endfor_declaration
	| source_text while_declaration
	| source_text endwhile_declaration
	| source_text switch_declaration
	| source_text case_declaration
	| source_text breaksw_declaration
	| source_text default_declaration
	| source_text endswitch_declaration
	| source_text let_declaration
	| source_text other_stuff
	| source_text error {
	    set_to_last_mode();
	    yyclearin;
	    yyerrok;
	  }
	;

other_stuff : TTNAME {printf("%s", ttid);}
	| TTNUM {printf("%s", ttid);}
	| TTREALNUM {printf("%s", ttid);}
	| TTWHITE {printf("%s", ttid);}
	;

switch_declaration : TTSWITCH {set_to_vpp_mode();} expression '\n'
		{
		    if (code_pointer != NULL)
		      cstack = push(cstack, create_generic_ll(CODE_POINTER,NULL,
							      code_pointer)
				    );
		    code_pointer = NULL;
		    cstack = push(cstack,
				  create_generic_ll(SWITCH_STRUCTURE, NULL,
						    create_switch_structure($3)
						    )
				  );
		    loop_struct_count++;
		    set_to_copy();
		}
	;

case_declaration : TTCASE {set_to_vpp_mode();} expression optional_colon '\n'
		{
		    if (code_pointer != NULL)
		      cstack = push(cstack, create_generic_ll(CODE_POINTER,NULL,
							      code_pointer)
				    );
		    code_pointer = NULL;
		    if (cstack != NULL) {
		      cstack = push(cstack, create_generic_ll(CASE_STRUCTURE,NULL,
							    create_case_structure($3))
				  );
		      set_to_last_mode();
		    }
 		    else {
		      fprintf(stderr,"ERROR : got default without matching switch!!!\n");
		      set_to_initial_mode();
		    }
		}
	;

optional_colon : %empty /* empty */
	| ':'
	;

default_declaration : TTDEFAULT {set_to_vpp_mode();} optional_colon vpp_line_termination
		{
		    if (code_pointer != NULL)
		      cstack = push(cstack, create_generic_ll(CODE_POINTER,NULL,
							      code_pointer)
				    );
		    code_pointer = NULL;
		    if (cstack != NULL) {
		      cstack = push(cstack, create_generic_ll(DEFAULT_STRUCTURE,NULL,
							    NULL)
				  );
		      set_to_last_mode();
		    }
 		    else {
		      fprintf(stderr,"ERROR : got default without matching switch!!!\n");
		      set_to_initial_mode();
		    }
		}
	;

breaksw_declaration : TTBREAKSW {set_to_vpp_mode();} vpp_line_termination
		{
		    if (code_pointer != NULL)
		      cstack = push(cstack, create_generic_ll(CODE_POINTER,NULL,
							      code_pointer)
				    );
		    code_pointer = NULL;
		    if (cstack != NULL) {
		      cstack = push(cstack, create_generic_ll(BREAKSW_STRUCTURE,NULL,
							    NULL)
				  );
		      set_to_last_mode();
		    }
 		    else {
		      fprintf(stderr,"ERROR : got breaksw without matching switch!!!\n");
		      set_to_initial_mode();
		    }
		}
	;

endswitch_declaration : TTENDSWITCH {set_to_vpp_mode();} vpp_line_termination_opt
		{
		    if (code_pointer != NULL)
		      cstack = push(cstack, create_generic_ll(CODE_POINTER,NULL,
							      code_pointer)
				    );
		    code_pointer = NULL;
		    if (cstack != NULL)
		      cstack = push(cstack, create_generic_ll(ENDSWITCH_STRUCTURE,NULL,
							    NULL)
				  );
 		    else
		      fprintf(stderr,"ERROR : got an endswitch without matching switch!!!\n");
		    if (loop_struct_count != 0) {
			loop_struct_count--;
			if (loop_struct_count == 0) {
			  eval_stack(cstack);
			  cstack = NULL;
			  set_to_initial_mode();
		        }
		    else set_to_last_mode();
		    }
		    if (cstack == NULL) set_to_initial_mode();
		}
        ;

while_declaration : TTWHILE {set_to_vpp_mode();} expression vpp_line_termination
		{
		    if (code_pointer != NULL)
		      cstack = push(cstack, create_generic_ll(CODE_POINTER,NULL,
							      code_pointer)
				    );
		    code_pointer = NULL;
		    cstack = push(cstack,
				  create_generic_ll(WHILE_STRUCTURE, NULL,
						    create_while_structure($3)
						    )
				  );
		    loop_struct_count++;
		    set_to_copy();
		}
	;

for_declaration : TTFOR {set_to_vpp_mode();}
		   '(' identifier '=' expression
		{
		    vp1 = create_variable_ref($4,$6,TRUE);
		    free($4); /* create_variable_ref duplicates the name */
		}
		   ';' expression ';' identifier '=' expression ')' vpp_line_termination
		{
		    if (code_pointer != NULL)
		      cstack = push(cstack, create_generic_ll(CODE_POINTER,NULL,
							      code_pointer)
				    );
		    code_pointer = NULL;

		    cstack = push(cstack,
				  create_generic_ll(FOR_STRUCTURE, NULL,
						    create_for_structure(vp1,$9,$11,$13)
						    )
				  );
		    loop_struct_count++;
		    set_to_copy();
		}
	;

endfor_declaration : TTENDFOR {set_to_vpp_mode();} vpp_line_termination_opt
		{
		    if (code_pointer != NULL)
		      cstack = push(cstack, create_generic_ll(CODE_POINTER,NULL,
							      code_pointer)
				    );
		    code_pointer = NULL;
		    if (cstack != NULL)
		      cstack = push(cstack, create_generic_ll(ENDFOR_STRUCTURE,NULL,
							    NULL)
				  );
 		    else
		      fprintf(stderr,"ERROR : got an endfor without matching for!!!\n");

		    if (loop_struct_count != 0) {
			loop_struct_count--;
			if (loop_struct_count == 0) {
			  eval_stack(cstack);
			  cstack = NULL;
			  set_to_initial_mode();
		        }
		    else set_to_last_mode();
		    }
		    if (cstack == NULL) set_to_initial_mode();
		}
	;

endwhile_declaration : TTENDWHILE {set_to_vpp_mode();} vpp_line_termination_opt
		{
		    if (code_pointer != NULL)
		      cstack = push(cstack, create_generic_ll(CODE_POINTER,NULL,
							      code_pointer)
				    );
		    code_pointer = NULL;
		    if (cstack != NULL)
		      cstack = push(cstack, create_generic_ll(ENDWHILE_STRUCTURE,NULL,
							    NULL)
				  );
		    else
		      fprintf(stderr,"ERROR : got an endwhile without matching while!!!\n");

		    if (loop_struct_count != 0) {
			loop_struct_count--;
			if (loop_struct_count == 0) {
			  eval_stack(cstack);
			  cstack = NULL;
			  set_to_initial_mode();
		        }
		    else set_to_last_mode();
		    }
		    if (cstack == NULL) set_to_initial_mode();
		}
	;

if_declaration : TTIF {set_to_vpp_mode();} expression vpp_line_termination
		{
		    if (code_pointer != NULL)
		      cstack = push(cstack, create_generic_ll(CODE_POINTER,NULL,
							      code_pointer)
				    );
		    code_pointer = NULL;
		    cstack = push(cstack,
				  create_generic_ll(IF_STRUCTURE, NULL,
						    create_if_structure($3)
						    )
				  );
		    loop_struct_count++;
		    set_to_copy();
		}
	;

ifdef_declaration : TTIFDEF {set_to_vpp_mode();} expression vpp_line_termination
		{
		    if (code_pointer != NULL)
		      cstack = push(cstack, create_generic_ll(CODE_POINTER,NULL,
							      code_pointer)
				    );
		    code_pointer = NULL;
		    cstack = push(cstack,
				  create_generic_ll(IFDEF_STRUCTURE, NULL,
						    create_if_structure($3)
						    )
				  );
		    loop_struct_count++;
		    set_to_copy();
		}
	;

ifndef_declaration : TTIFNDEF {set_to_vpp_mode();} expression vpp_line_termination
		{
		    if (code_pointer != NULL)
		      cstack = push(cstack, create_generic_ll(CODE_POINTER,NULL,
							      code_pointer)
				    );
		    code_pointer = NULL;
		    cstack = push(cstack,
				  create_generic_ll(IFNDEF_STRUCTURE, NULL,
						    create_if_structure($3)
						    )
				  );
		    loop_struct_count++;
		    set_to_copy();
		}
	;

else_declaration : TTELSE {set_to_vpp_mode();} vpp_line_termination
		{
		    if (code_pointer != NULL)
		      cstack = push(cstack, create_generic_ll(CODE_POINTER,NULL,
							      code_pointer)
				    );
		    code_pointer = NULL;
		    if (cstack != NULL)
		      cstack = push(cstack, create_generic_ll(ELSE_STRUCTURE,NULL,
							    NULL)
				  );
		    else
		      fprintf(stderr,"ERROR : got an else without matching if!!!\n");
		    set_to_last_mode();
		}
	;

endif_declaration : TTENDIF {set_to_vpp_mode();} vpp_line_termination_opt
		{
		    if (code_pointer != NULL)
		      cstack = push(cstack, create_generic_ll(CODE_POINTER,NULL,
							      code_pointer)
				    );
		    code_pointer = NULL;
		    if (cstack != NULL)
		      cstack = push(cstack, create_generic_ll(ENDIF_STRUCTURE,NULL,
					    NULL)
				    );
 		    else
		      fprintf(stderr,"ERROR : got an endif without matching if!!!\n");
		    if (loop_struct_count != 0) {
			loop_struct_count--;
			if (loop_struct_count == 0) {
			  eval_stack(cstack);
			  cstack = NULL;
			  set_to_initial_mode();
		        }
		    else set_to_last_mode();
		    }
		    if (cstack == NULL) set_to_initial_mode();
		}
        ;

vpp_line_termination_opt : %empty /* empty */
	| vpp_line_termination
	;

vpp_line_termination : '\n'
	| TTCOMMENT
	| TTCOMMENT2
	;

let_declaration : TTLET {set_to_vpp_mode();}
		   identifier '=' expression optional_semi vpp_line_termination_opt
		{
		  if (loop_struct_count > 0) {
		    if (code_pointer != NULL)
		      cstack = push(cstack, create_generic_ll(CODE_POINTER,NULL,
			    		      code_pointer)
				   );
		    code_pointer = NULL;
		    cstack = push(cstack, create_generic_ll(LET_STRUCTURE,NULL,
							  create_variable_ref($3,$5,FALSE))
			         );
		    free($3); /* create_variable_ref duplicates the name */
		  }
		  else {
		    create_variable_ref($3,$5, TRUE);
		  }
		  set_to_last_mode();
		}
	;

optional_semi : %empty /* empty */
	| ';'
	;

expression : primary {$$ = $1;}
	/*
	 * unary operators ...
	 *	+ - ! ~ & ~& | ^| ^  ~^
	 */
	| '+' primary %prec UNARY {$$ = create_expression(UPLUS,$2,NULL,NULL);}
	| '-' primary %prec UNARY {$$ = create_expression(UMINUS,$2,NULL,NULL);}
	| '!' primary %prec UNARY {$$ = create_expression(UNOT,$2,NULL,NULL);}
	| '~' primary %prec UNARY {$$ = create_expression(UTILDA,$2,NULL,NULL);}
	| '&' primary %prec UNARY {$$ = create_expression(UAND,$2,NULL,NULL);}
	| TTL_NAND primary %prec UNARY {$$ = create_expression(UNAND,$2,NULL,NULL);}
	| TTL_NOR primary %prec UNARY /* +++ lrm : NOTE not in lrm */ {$$ = create_expression(UNOR,$2,NULL,NULL);}
	| '|' primary %prec UNARY {$$ = create_expression(UPIPE,$2,NULL,NULL);}
	| '^' primary %prec UNARY {$$ = create_expression(UCARAT,$2,NULL,NULL);}
	| TTL_XNOR primary %prec UNARY {$$ = create_expression(UXNOR,$2,NULL,NULL);}
	/*
 	 * binary operators ...
	 *	+ - * / % == != && || < <= > >= & | ^ >> <<
 	 */
	| expression '+' expression {$$ = create_expression(ADD,$1,$3,NULL);}
	| expression '-' expression {$$ = create_expression(SUB,$1,$3,NULL);}
	| expression '*' expression {$$ = create_expression(MULT,$1,$3,NULL);}
	| expression '/' expression {$$ = create_expression(DIV,$1,$3,NULL);}
	| expression '%' expression {$$ = create_expression(MOD,$1,$3,NULL);}
	| expression TTL_EQ expression {$$ = create_expression(EQ,$1,$3,NULL);}
	| expression TTL_NEQ expression {$$ = create_expression(NEQ,$1,$3,NULL);}
	| expression TTL_AND expression {$$ = create_expression(AND,$1,$3,NULL);}
	| expression TTL_OR expression {$$ = create_expression(OR,$1,$3,NULL);}
	| expression '<' expression {$$ = create_expression(LT,$1,$3,NULL);}
	| expression TTL_LEQ expression {$$ = create_expression(LEQ,$1,$3,NULL);}
	| expression '>' expression {$$ = create_expression(GT,$1,$3,NULL);}
	| expression TTL_GEQ expression {$$ = create_expression(GEQ,$1,$3,NULL);}
	| expression '&' expression {$$ = create_expression(BITAND,$1,$3,NULL);}
	| expression '|' expression {$$ = create_expression(BITOR,$1,$3,NULL);}
	| expression '^' expression {$$ = create_expression(BITXOR,$1,$3,NULL);}
	| expression TTL_SHIFTR expression {$$ = create_expression(SHIFTR,$1,$3,NULL);}
	| expression TTL_SHIFTL expression {$$ = create_expression(SHIFTL,$1,$3,NULL);}
	| expression TT_POWER expression {$$ = create_expression(POWER,$1,$3,NULL);}
	| TTLOG2 '(' expression ')' {$$ = create_expression(LOG2,$3,NULL,NULL);}
	| TTROUND '(' expression ')' {$$ = create_expression(ROUND,$3,NULL,NULL);}
	| TTCEIL '(' expression ')' {$$ = create_expression(CEIL,$3,NULL,NULL);}
	| TTFLOOR '(' expression ')' {$$ = create_expression(FLOOR,$3,NULL,NULL);}
	| TTEVEN '(' expression ')' {$$ = create_expression(EVEN,$3,NULL,NULL);}
	| TTODD '(' expression ')' {$$ = create_expression(ODD,$3,NULL,NULL);}
	| TTMAX '(' expression ',' expression ')' {$$ = create_expression(MAX,$3,$5,NULL);}
	| TTMIN '(' expression ',' expression ')' {$$ = create_expression(MIN,$3,$5,NULL);}
	| TTABS '(' expression ')' {$$ = create_expression(ABS,$3,NULL,NULL);}
	| TTSTOI '(' expression ')' {$$ = create_expression(STOI,$3,NULL,NULL);}
	| TTITOS '(' expression ',' expression ')' {$$ = create_expression(ITOS,$3,$5,NULL);}
	| TTSUBSTR '(' expression ',' expression ',' expression ')' {$$ = create_expression(SUBSTR,$3,$5,$7);}
	| TTSYSTEM '(' expression ')' {$$ = create_expression(SYSTEM,$3,NULL,NULL);}
	;

primary : TTNUM
		{$$ = create_primary(NMBR,ttid,NULL,NULL,NULL);}
	| TTREALNUM
		{$$ = create_primary(REAL,ttid,NULL,NULL,NULL);}
	| TTNAME
		{$$ = create_primary(STRING,ttid,NULL,NULL,NULL);}
	| TTQS {
	    	  $$ = create_primary(QUOTED_STRING,ttid,NULL,NULL,NULL);
	       }
	| '(' expression ')' {$$ = $2;}
	;

identifier : TTNAME
		{
		$$ = (char *) malloc(strlen(ttid) + 1);
		strcpy($$, ttid);
		}
	;

/**********************************************************************
 *
 * end of included from previous yacc..
 *
 **********************************************************************/
%%

/*
void
VPPerror(VPPLTYPE *yylloc, VPPscan_t scanner, errHandle *eh, const char *s);
{
    int len_tok; 
    int len_line;
    int i;

    fprintf(stderr,"%5d:%s\n",nl_count-1,old_line);
    fprintf(stderr,"%5d:%s\n",nl_count,current_line);
    len_tok = strlen(yytext);
    len_line = strlen(current_line);
    if ((len_line-len_tok) > 0) {
	for (i=0; i<(len_line-len_tok-1+7); i++) fprintf(stderr," ");
	
	for (i=len_line-len_tok; i<len_line; i++) fprintf(stderr,"^");
	fprintf(stderr,"\n");
    }
    fprintf(stderr,"%s\n\tfile '%s'",s, current_file);
    fprintf(stderr," near line %d\n",nl_count);

    ++yyerror_count;
    if (yyerror_count > 100) {
	fflush(stdout);
	fprintf(stderr, "\nToo many errors, giving up.\n");
	exit(yyerror_count);
    }
}
*/
void 
VPPerror(VPPLTYPE *yylloc, vppscan_t scanner, errHandle *eh, GOutputStream *g_stream, const char *msg)
{
        if (!eh) {
            die(" because of %s", msg);
            return;
        }
        eh->pErr(eh, msg, yylloc->first_line, yylloc->first_column, yylloc->last_line, yylloc->last_column);
	fprintf(stderr, "parsing failed at: ");
	YY_LOCATION_PRINT(stderr, *yylloc);
	die(" because of %s", msg);
}
