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

#define VPPINTEGER 0
#define VPPREAL 1
#define VPPSTRING 3
#define VPPQUOTED_STRING 98
#define VPPNMBR 99

#define VPPADD 4
#define VPPSUB 5
#define VPPMULT 6
#define VPPDIV 7
#define VPPMOD 8
#define VPPEQ 9
#define VPPNEQ 10
#define VPPCASEEQ 11
#define VPPCASENEQ 12
#define VPPAND 13
#define VPPOR 14
#define VPPLT 15
#define VPPLEQ 16
#define VPPGT 17
#define VPPGEQ 18
#define VPPBITAND 19
#define VPPBITOR 20
#define VPPBITXOR 21
#define VPPBITXNOR 22
#define VPPSHIFTR 23
#define VPPSHIFTL 24

#define VPPUPLUS 25
#define VPPUMINUS 26
#define VPPUNOT 27
#define VPPUTILDA 28
#define VPPUAND 29
#define VPPUNAND 30
#define VPPUNOR 31
#define VPPUPIPE 32
#define VPPUCARAT 33
#define VPPUXNOR 34

#define VPPTRINARY 35

#define VPPID_SINGLE_EXPR 36
#define VPPID_DOUBLE_EXPR 37
#define VPPCONCATENATION 38
#define VPPMULTIPLE_CONCATENATION 39
#define VPPFUNCTION 40

#define VPPMINTYPMAX 41
#define VPPPOWER 42
#define VPPLOG2 43
#define VPPROUND 44
#define VPPCEIL 45
#define VPPFLOOR 46
#define VPPMAX 47
#define VPPMIN 48
#define VPPABS 49
#define VPPSTOI 50
#define VPPITOS 51
#define VPPSUBSTR 52
#define VPPSYSTEM 53
#define VPPEVEN 54
#define VPPODD 55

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

other_stuff : TTNAME {g_output_stream_printf(g_stream, NULL, NULL, NULL, "%s", ttid);}
	| TTNUM {g_output_stream_printf(g_stream, NULL, NULL, NULL, "%s", ttid);}
	| TTREALNUM {g_output_stream_printf(g_stream, NULL, NULL, NULL, "%s", ttid);}
	| TTWHITE {g_output_stream_printf(g_stream, NULL, NULL, NULL, "%s", ttid);}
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
	| '+' primary %prec UNARY {$$ = create_expression(VPPUPLUS,$2,NULL,NULL);}
	| '-' primary %prec UNARY {$$ = create_expression(VPPUMINUS,$2,NULL,NULL);}
	| '!' primary %prec UNARY {$$ = create_expression(VPPUNOT,$2,NULL,NULL);}
	| '~' primary %prec UNARY {$$ = create_expression(VPPUTILDA,$2,NULL,NULL);}
	| '&' primary %prec UNARY {$$ = create_expression(VPPUAND,$2,NULL,NULL);}
	| TTL_NAND primary %prec UNARY {$$ = create_expression(VPPUNAND,$2,NULL,NULL);}
	| TTL_NOR primary %prec UNARY /* +++ lrm : NOTE not in lrm */ {$$ = create_expression(VPPUNOR,$2,NULL,NULL);}
	| '|' primary %prec UNARY {$$ = create_expression(VPPUPIPE,$2,NULL,NULL);}
	| '^' primary %prec UNARY {$$ = create_expression(VPPUCARAT,$2,NULL,NULL);}
	| TTL_XNOR primary %prec UNARY {$$ = create_expression(VPPUXNOR,$2,NULL,NULL);}
	/*
 	 * binary operators ...
	 *	+ - * / % == != && || < <= > >= & | ^ >> <<
 	 */
	| expression '+' expression {$$ = create_expression(VPPADD,$1,$3,NULL);}
	| expression '-' expression {$$ = create_expression(VPPSUB,$1,$3,NULL);}
	| expression '*' expression {$$ = create_expression(VPPMULT,$1,$3,NULL);}
	| expression '/' expression {$$ = create_expression(VPPDIV,$1,$3,NULL);}
	| expression '%' expression {$$ = create_expression(VPPMOD,$1,$3,NULL);}
	| expression TTL_EQ expression {$$ = create_expression(VPPEQ,$1,$3,NULL);}
	| expression TTL_NEQ expression {$$ = create_expression(VPPNEQ,$1,$3,NULL);}
	| expression TTL_AND expression {$$ = create_expression(VPPAND,$1,$3,NULL);}
	| expression TTL_OR expression {$$ = create_expression(VPPOR,$1,$3,NULL);}
	| expression '<' expression {$$ = create_expression(VPPLT,$1,$3,NULL);}
	| expression TTL_LEQ expression {$$ = create_expression(VPPLEQ,$1,$3,NULL);}
	| expression '>' expression {$$ = create_expression(VPPGT,$1,$3,NULL);}
	| expression TTL_GEQ expression {$$ = create_expression(VPPGEQ,$1,$3,NULL);}
	| expression '&' expression {$$ = create_expression(VPPBITAND,$1,$3,NULL);}
	| expression '|' expression {$$ = create_expression(VPPBITOR,$1,$3,NULL);}
	| expression '^' expression {$$ = create_expression(VPPBITXOR,$1,$3,NULL);}
	| expression TTL_SHIFTR expression {$$ = create_expression(VPPSHIFTR,$1,$3,NULL);}
	| expression TTL_SHIFTL expression {$$ = create_expression(VPPSHIFTL,$1,$3,NULL);}
	| expression TT_POWER expression {$$ = create_expression(VPPPOWER,$1,$3,NULL);}
	| TTLOG2 '(' expression ')' {$$ = create_expression(VPPLOG2,$3,NULL,NULL);}
	| TTROUND '(' expression ')' {$$ = create_expression(VPPROUND,$3,NULL,NULL);}
	| TTCEIL '(' expression ')' {$$ = create_expression(VPPCEIL,$3,NULL,NULL);}
	| TTFLOOR '(' expression ')' {$$ = create_expression(VPPFLOOR,$3,NULL,NULL);}
	| TTEVEN '(' expression ')' {$$ = create_expression(VPPEVEN,$3,NULL,NULL);}
	| TTODD '(' expression ')' {$$ = create_expression(VPPODD,$3,NULL,NULL);}
	| TTMAX '(' expression ',' expression ')' {$$ = create_expression(VPPMAX,$3,$5,NULL);}
	| TTMIN '(' expression ',' expression ')' {$$ = create_expression(VPPMIN,$3,$5,NULL);}
	| TTABS '(' expression ')' {$$ = create_expression(VPPABS,$3,NULL,NULL);}
	| TTSTOI '(' expression ')' {$$ = create_expression(VPPSTOI,$3,NULL,NULL);}
	| TTITOS '(' expression ',' expression ')' {$$ = create_expression(VPPITOS,$3,$5,NULL);}
	| TTSUBSTR '(' expression ',' expression ',' expression ')' {$$ = create_expression(VPPSUBSTR,$3,$5,$7);}
	| TTSYSTEM '(' expression ')' {$$ = create_expression(VPPSYSTEM,$3,NULL,NULL);}
	;

primary : TTNUM
		{$$ = create_primary(VPPNMBR,ttid,NULL,NULL,NULL);}
	| TTREALNUM
		{$$ = create_primary(VPPREAL,ttid,NULL,NULL,NULL);}
	| TTNAME
		{$$ = create_primary(VPPSTRING,ttid,NULL,NULL,NULL);}
	| TTQS {
	    	  $$ = create_primary(VPPQUOTED_STRING,ttid,NULL,NULL,NULL);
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
