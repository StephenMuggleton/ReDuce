%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%	Translate
%		Generate H22 programs from Regex
%	Author: S.H. Muggleton
%	Date: 25th March, 2025
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

:- [utils].

% Translate_head reduced sequence into definitions.
% eg translate_head(cycles,[a,star(0),c,star(1),star(2)],0).
%    gives
%
% cycles(X,Y) :- a(X,Z), cycles(Z,Y).
% cycles1(X,Y) :- star0(X,Z), cycles2(Z,Y).
% cycles2(X,Y) :- c(X,Z), cycles3(Z,Y).
% cycles3(X,Y) :- star1(X,Z), star2(Z,Y).

translate_head(Pred,[X],0) :-
	convert(X,X1),
	writes([Pred,'(X,Y)',' :- ',X1,'(','X,Z).']), nl, nl,
	!.
translate_head(Pred,[X],N) :-
	convert(X,X1),
	writes([Pred,'_',N,'(X,Y)',' :- ',X1,'(','X,Z).']), nl, nl,
	!.
translate_head(Pred,[X,Y],N) :-
	convert(X,X1), convert(Y,Y1),
	writes([Pred,'_',N,'(X,Y)',' :- ',X1,'(','X,Z), ',Y1,'(Z,Y).']), nl, nl,
	!.
translate_head(Pred,[X|Rest],N) :-
	convert(X,X1),
	N1 is N+1,
	translate_head1(Pred,X1,N),
	nl, nl,
	translate_head(Pred,Rest,N1), !.


translate_head1(Pred,X,0) :-
	writes([Pred,'(X,Y)',' :- ',X,'(','X,Z), ',Pred,'_',1,'(Z,Y).']),
	!.
translate_head1(Pred,X,N) :-
	N1 is N+1,
	writes([Pred,'_',N,'(X,Y)',' :- ',X,'(','X,Z), ',Pred,'_',N1,'(Z,Y).']),
	!.

% Translate_headSs reduced sequence of sequences into multi-clause
%	definitionsj
% eg translate_head(cycles,[a,star(0),c,star(1),star(2)],0).

translate_headSs(_,[],_) :- !.
translate_headSs(Pred,[X|Y],N) :-
	translate_head(Pred,X,N),
	translate_headSs(Pred,Y,N).

% Translate_defns takes a set of definitions and prints them as
%	Prolog definitions.

translate_defns([]).
translate_defns([N=[X,Y]|Rest]) :-
	convert(N,Hd),
	convert(X,Bd1),
	convert(Y,Bd2),
	writes([Hd,'(X,Y)',' :- ',Bd1,'(','X,Z), ',Bd2,'(Z,Y).']), nl,nl,
	translate_defns(Rest), !.

convert(N,DefnN) :-
	integer(N), N>=0,
	atom_chars(defn,ListDefn),
	atom_chars(N,ListN),
	appends([ListDefn,['_'],ListN],ListDefnN),
	atom_chars(DefnN,ListDefnN), !.
convert(star(N),Star_N) :-
	atom_chars(star,ListStar),
	atom_chars(N,ListN),
	appends([ListStar,['_'],ListN],ListStarN),
	atom_chars(Star_N,ListStarN), !.
convert(X,X).

% Translate_stars takes a list of star_N names and prints them as
%	Prolog definitions.

translate_star_Ns([]).
translate_star_Ns([Star_N|Rest]) :-
	atom_chars(Star_N,ListStar_N),
	atom_chars('star_',ListStar),
	append(ListStar,List,ListStar_N),
	% atom_chars(Atom,List),
	translate_star_Ns1(List,Pred), !,
	writes([Star_N,'(X,Y) :- eq(X,Z), eq(Z,Y).']), nl,
	writes([Star_N,'(X,Y) :- ',Pred,'(X,Z), ',Star_N, '(Z,Y).']), nl, nl,
	translate_star_Ns(Rest).

translate_star_Ns1(NumList,Defn_N) :-
	number_string(Num,NumList), !,
	number(Num),
	atom_chars('defn_',ListDefn),
	append(ListDefn,NumList,List_Defn_N),
	atom_chars(Defn_N,List_Defn_N).
translate_star_Ns1(Atoms,Atom) :-
	atom_chars(Atom,Atoms), !.

% Translate_prims takes a list of primitive names and prints them as
%	Prolog definitions.

translate_prims(Seq1) :-
	sort(Seq1,Seq2),
	translate_prims1(Seq2).

translate_prims1([]) :-
	write('eq(X,X).'), nl,
	!.
translate_prims1([Prim|Rest]) :-
	writes([Prim,'([',Prim,'|T],T).']), nl, nl,
	translate_prims1(Rest).
