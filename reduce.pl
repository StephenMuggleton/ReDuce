%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%	Reduce - 3 stage inductive inference
%		Compile (see compile.pl) -->
%		Replace (see replace.pl) -->
%		Translate (see translate.pl)
%	Author: S.H. Muggleton
%	Date: 25th March, 2025
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

:- [replace].

% Reduce and print the initial sequence (Seq1) for learning Pred into the
%  1) head sequence (Se2), 2) definitions (Dfns2) and 3) star_N definitions.
%
%  eg1 reduce(revupc,[call1,pop,upcase,push,pop,upcase,push,pop,upcase,push,pop,upcase,push,return1]). Time taken 0.0005 seconds.
%	Top level is [call1,star_1,return1]
%  eg2 reduce(revupc,[call1,pop,upcase,push,pop,upcase,push,pop,upcase,push,pop,upcase,push,return1,sep1,call1,pop,upcase,push,pop,upcase,push,pop,upcase,push,pop,upcase,push,return1,sep2,call1,pop,upcase,push,pop,upcase,push,pop,upcase,push,pop,upcase,push,return1]). Time taken 0.0015 seconds.
%	Top level is [3,sep1,3,sep2,3]
%  eg3 reduce(revupc,[call1,pop,upcase,push,pop,upcase,push,pop,upcase,push,pop,upcase,push,return1,sep1,call1,pop,pop,upcase,push,pop,upcase,push,pop,upcase,push,pop,upcase,push,return1,sep2,call1,pop,upcase,push,pop,upcase,push,pop,upcase,push,pop,upcase,push,return1]). Time taken 0.0020 seconds.
%	Top level is [3,sep1,call1,star_pop,0,2,sep2,3]
%  eg4 reduce(bigben,[a,f,g,c,gap1,f,g,a,f,gap2,a,g,f,c,gap3,c,g,a,f,gap4,f,gap5,a,f,g,c,gap6,f,g,a,f,gap7,a,g,f,c,gap8,c,g,a,f,gap9,f,f]).
%  eg5 reduce(bigben,[a,f,g,c,gap,f,g,a,f,gap,a,g,f,c,gap,c,g,a,f,gap,f,gap,a,f,g,c,gap,f,g,a,f,gap,a,g,f,c,gap,c,g,a,f,gap,f,f]).

reduce(Pred,Seq1) :-
	rounds(Seq1,[],1,Seq2,Dfns2,_,Stars_Ns),
	write('============================================================================'), nl,
	translate_head(Pred,Seq2,0),
	reverse(Dfns2,Dfns3),
	translate_defns(Dfns3),
	translate_star_Ns(Stars_Ns),
	translate_prims(Seq1),
	write('============================================================================'), nl,
	!.

% eg reduceSs(abs,[[a,b,b,c,d,d,e],[a,f,f,c,g,g,e]]).

reduceSs(Pred,Seq1) :-
	time(roundsSs(Seq1,[],0,Seq2,Dfns2,_,Stars_Ns)),
	translate_headSs(Pred,Seq2,0),
	reverse(Dfns2,Dfns3),
	translate_defns(Dfns3),
	translate_star_Ns(Stars_Ns),
	translate_prims(Seq1), !.
