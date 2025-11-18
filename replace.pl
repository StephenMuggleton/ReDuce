%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
%	Replace
%		Successive rounds of fold and star reductions to produce
%		RegExs. The greedy search uses steepest-descent approach based
%			on Bayes' tradeoff function
%	Author: S.H. Muggleton
%	Date: 25th March, 2025
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

:- [utils,translate].

% Substitute Pattern1 by Pattern2 in List1 to produce List2
% eg, Based on PhoneMessages A8 5/3/2025 Revupc example:
%	?- subst([b,c,d],[u],[a,b,c,d,b,c,d,g,h],List2).
%	List2 = [a, u, b, c, d, g, h]

subst(Pat1,Pat2,List1,List2) :-
	append(Prf1,Suf1,List1),
	append(Pat1,Suf2,Suf1),
	appends([Prf1,Pat2,Suf2],List2), !.

% Substitute all occurrences of Pattern1 by Pattern2 in List1 to produce List2
% eg,
%	?- substall([b,c,d],[u],[a,b,c,d,b,c,d,g,h],List2).
%	List2 = [a, u, u, g, h].

substall(Pat1,Pat2,List1,List2) :-
	subst(Pat1,Pat2,List1,List3),
	substall(Pat1,Pat2,List3,List2), !.
substall(_,_,L,L) :- !.

% Substitute all occurrences of Pattern1 by Pattern2 in a List of Lists
% LList1 to produce LList2
% eg,
%	?- substalls([b,c,d],[u],[a,[b,c,d],b,c,d,g,h],LList2).
%	List2 = [a, [u], u, g, h].
%	?- substalls([b,c,d],[u],[a,[b,c,d],[a,[b,c,d,e]],b,c,d,g,h],LList2).
%	List2 = [a,[b,c,d],[a,[u,e]],u,g,h]

substalls(Pat1,Pat2,List1,List2) :-
        subst(Pat1,Pat2,List1,List3),
        substalls(Pat1,Pat2,List3,List2), !.
substalls(Pat1,Pat2,[H1|T1],[H2|T2]) :-
	substalls(Pat1,Pat2,H1,H2),
	substalls(Pat1,Pat2,T1,T2), !.
substalls(_,_,L,L) :- !.


% Find the frequencies F of all subsequencies of length N in sequence S.
% eg	?- freqn(2,[a,b,c,d,b,c,d,b,c,d,b,c,d,e],F).

freqn(N,S,F) :-
	length(Sub,N),
	findall(Sub,(subsequence(S,Sub)),Bag),
	msort(Bag,Sorted),
	% write(Sorted), nl,
	countbag(Sorted,F).
	% write(F), nl.

% Find the frequencies F of all subsequencies of length N in sequence
%	of sequences Ss.
% eg	?- freqnSs(2,[[a,b,c,d,e,x,y,z],[a,b,f,g,h,x,y,z]],F).

freqnSs(N,Ss,F) :-
	length(Sub,N),
	findall(Sub,(member(S,Ss),subsequence(S,Sub)),Bag),
	msort(Bag,Sorted),
	countbag(Sorted,F),
	% write(F),
	nl.

% Pair substitution involves replacing the highest pair freqeuncy in a sequence
%	by a variable.
% eg	?- maxfreq([[a, b]^1, [b, c]^1, [c, d]^3, [d, c]^2, [d, e]^1],[c, d]^3)

pr_subst(S,F) :-
	freqn(2,S,F).

maxfreq([(X^N)],(_^M),(X^N)) :- N>M, !.
maxfreq([(_^_)],(Y^M),(Y^M)) :- !.
maxfreq([(X^N)|T],V,Max) :-
	var(V), maxfreq(T,(X^N),Max), !.
maxfreq([(X^N)|T],(_^M),Max) :-
	N>M,
	maxfreq(T,(X^N),Max), !.
maxfreq([_|T],(Y^M),Max) :-
	maxfreq(T,(Y^M),Max), !.

% Starring involves replacing subsequences of symbol S by star(S).
% eg	?- star([a,b,b,c,d,d,e],[a, star(b), c, star(d), e]).

star([],[],S,S) :- !.
star([X],[X],S,S) :- !.
star([X,X|L],[StarX|Rest],S1,[StarX|S2]) :-
	convert(star(X),StarX),
	sameprefix(L,X,Suffix),
	star(Suffix,Rest,S1,S2), !.
star([X,Y|L],[X|Rest],S1,S2) :-
	X\=Y,
	star([Y|L],Rest,S1,S2), !.

% Starring involves replacing subsequences in sequence of sequences S by
%		star(S).
% eg	?- starSs([[a,b,b,c,d,d,e],[a,f,f,c,g,g,e]],
%		[[a, star_b, c, star_d, e], [a, star_f, c, star_g, e]],S2,
%		  [star_f, star_g, star_b, star_d|S2]).

starSs([],[],Ss,Ss) :- !.
starSs([S1|Ss1],[S2|Ss2],Ss3,Ss4) :-
	star(S1,S2,Ss3,Ss5),
	starSs(Ss1,Ss2,Ss5,Ss4), !.

sameprefix([],_,[]) :- !.
sameprefix(L,X,L) :-
	L=[Y|_],
	X\=Y, !.
sameprefix(L1,X,Rest) :-
	L1=[X|L2],
	sameprefix(L2,X,Rest), !.

% Do a "round" of compacting rewrites, consisting of a) "starring"
%	and b) a substitution of high frequence pairs by a name
%	eg R1 is round([a,b,c,d,c,d,c,d,e],[],1,[a,b,1,1,1,e],[1=[c,d]],2)
%	R2 is round([a, b, 1, 1, 1, e],[],1,[a,b,1,1,1,e],[1=[c,d]],2)

round(Seq1,Dfns1,N1,Seq2,Dfns2,N2,Stars1,Stars2) :-
	star(Seq1,Seq3,Stars1,Stars2),
	freqn(2,Seq3,F),
	maxfreq(F,(_^0),Pair^(Freq)),
	((Freq>1) -> (substall(Pair,[N1],Seq3,Seq2),Dfns2=[N1=Pair|Dfns1]);
		(Seq2=Seq3, Dfns2=Dfns1)
	) ,
	% write(Seq2), nl,
	N2 is N1+1.

% Do a "roundSs" of compacting rewrites on sequence of sequences, consisting
%	of a) "starring" and b) a substitution of high frequence pairs by a name
%	eg R1 is roundSs([[a,b,b,c,d,d,e],[a,f,f,c,g,g,e]],[],1,
%			Ss2,Dfns2,N2,Stars1,Stars2).

roundSs(Ss1,Dfns1,N1,Ss2,Dfns2,N2,Stars1,Stars2) :-
	starSs(Ss1,Ss3,Stars1,Stars2),
	freqnSs(2,Ss3,F),
	maxfreq(F,(_^0),Pair^(Freq)),
	((Freq>1) -> (substall(Pair,[N1],Ss3,Ss2),Dfns2=[N1=Pair|Dfns1]);
		(Ss2=Ss3, Dfns2=Dfns1)
	) ,
	% write(Ss2), nl,
	N2 is N1+1.

% Closure of round is rounds.
%	<star, rewrite, .., star>
%	eg rounds([call1,pop,upcase,push,pop,upcase,push,pop,upcase,push,pop,upcase,push,return1],1,[call1,star(2),return1],[2=[1,push],1=[pop,upcase]],4). Time taken 0.0005 seconds.
%	eg rounds([a,b, c,d,e,f, g,h,i,j, c,d,e,f, g,h,i,j, w,x],[],1,[a,b,star(7),w,x],[7=[6,j],6=[5,i],5=[4,h],4=[3,g],3=[2,f],2=[1,e],1=[c,d]],9).
%	eg rounds([a,b, c,d,e,f, g,h,i,j, k,l,m,n, o,p,q,r,c,d,e,f, g,h,i,j, k,l,m,n, o,p,q,r,c,d,e,f, g,h,i,j, k,l,m,n, o,p,q,r,s,t],[],1,Seq2,Dfns2,N2).
%
% Note that multiple examples with the same underlying program can
%	be identified as follows.
% rounds([a,b,c,d,c,d,e,f,sep1,a,b,c,d,c,d,c,d,c,d,e,f,sep2,a,b,c,d,c,d,c,d,c,d,c,d,e,f],[],1,X,Y,Z).
% Produces
% X = [5, sep1, 5, sep2, 5],
% Y = [5=[4, f], 4=[3, e], 3=[2, star(1)], 2=[a, b], 1=[c, d]],
% Z = 6.
% NB. Repeated folding avoids the need for deductive testing.
%
% Reduce learns cycles within cycles below.	*** See rub.pl ***
% rounds([a,b,c,b,c,d,e,d,e,f,b,c,b,c,d,e,d,e,f,b,c,b,c,d,e,d,e,g,b,c,b,c,d,e,d,e,g],[],0,Seq2,Dfns2,N2).
% Produces
% Seq2 = [a, star(3), star(4)]
% Dfns2 = [4=[2, g], 3=[2, f], 2=[star(0), star(1)], 1=[d, e], 0=[b, c]]
% N2 = 6.

rounds(Seq1,Dfns1,N1,Seq2,Dfns2,N2,Stars) :-
	rounds1(Seq1,Dfns1,N1,Seq3,Dfns2,N2,[],Stars1),
	star(Seq3,Seq2,Stars1,Stars2), 
	sort(Stars2,Stars), !.

rounds1(Seq1,Dfns1,N1,Seq2,Dfns2,N2,Stars1,Stars2) :-
	round(Seq1,Dfns1,N1,Seq3,Dfns3,N3,Stars1,Stars3),
	(Dfns3\=Dfns1;Seq3\=Seq1),
	rounds1(Seq3,Dfns3,N3,Seq2,Dfns2,N2,Stars3,Stars2), !.
rounds1(Seq,Dfns,N,Seq,Dfns,N,Stars,Stars) :- !.


% Closure of roundSs is roundsSs.
%	<star, rewrite, .., star>
%	eg R1 is roundsSs([[a,b,b,c,d,d,e],[a,f,f,c,g,g,e]],[],1,
%			Ss2,Dfns2,N2,Stars).

roundsSs(Seq1,Dfns1,N1,Seq2,Dfns2,N2,Stars) :-
	roundsSs1(Seq1,Dfns1,N1,Seq3,Dfns2,N2,[],Stars1),
	star(Seq3,Seq2,Stars1,Stars2), 
	sort(Stars2,Stars), !.

roundsSs1(Seq1,Dfns1,N1,Seq2,Dfns2,N2,Stars1,Stars2) :-
	roundSs(Seq1,Dfns1,N1,Seq3,Dfns3,N3,Stars1,Stars3),
	(Dfns3\=Dfns1;Seq3\=Seq1),
	roundsSs1(Seq3,Dfns3,N3,Seq2,Dfns2,N2,Stars3,Stars2), !.
roundsSs1(Seq,Dfns,N,Seq,Dfns,N,Stars,Stars) :- !.
