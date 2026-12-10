#############################################################################
##
##  This file is part of PerfGrp, the GAP library of finite perfect groups.
##
##  SPDX-License-Identifier: GPL-2.0-or-later
##
##  Converts data files from the old format, with a function returning the
##  relators and subgroup generators, to letter strings (see PerfGrpWords in
##  gap/perf.gi). Everything else in the file is kept as it is. The result is
##  read back and checked against the old data before this returns.
##
##  Only entries whose generators are named a, b, c, ... in this order are
##  converted, so that the letters in the strings are the generator names.
##  Other entries keep their function.
##
##  Usage, from the package directory:
##
##    gap -q --quitonbreak --packagedirs . dev/convert-data.g \
##        -c 'PerfGrpConvertFile("data/perf1.grp", "data/perf1.grp"); QUIT;'
##
LoadPackage( "perfgrp" );

BindGlobal( "PerfGrpWordString", function( w )
  local rep;
  rep := LetterRepAssocWord( w );
  if Length( rep ) = 0 then
    Error( "the identity cannot be encoded" );
  fi;
  return List( rep, function( i )
    if i > 0 then
      return CharInt( IntChar( 'a' ) + i - 1 );
    fi;
    return CharInt( IntChar( 'A' ) - i - 1 );
  end );
end );

# the words replacing the function <data>[3], or fail if its generators
# are not named a, b, c, ...
BindGlobal( "PerfGrpEncodeWords", function( data )
  local names, gens, words;
  names := List( data[2], c -> [ c ] );
  if Length( names ) > 26 or
     data[2] <> "abcdefghijklmnopqrstuvwxyz"{ [ 1 .. Length( names ) ] } or
     NumberArgumentsFunction( data[3] ) <> Length( names ) or
     NamesLocalVariablesFunction( data[3] ){ [ 1 .. Length( names ) ] }
       <> names then
    return fail;
  fi;
  gens := GeneratorsOfGroup( FreeGroup( names ) );
  words := CallFuncList( data[3], gens );
  return Concatenation( [ words[1] ], words[2] );
end );

BindGlobal( "PerfGrpTrailingNewlines", function( text )
  local n;
  n := 0;
  while n < Length( text ) and text[ Length( text ) - n ] = '\n' do
    n := n + 1;
  od;
  return n;
end );

BindGlobal( "PerfGrpIsSepChar",
  c -> not ( IsAlphaChar( c ) or IsDigitChar( c ) or c = '_' ) );

# <lines> with the text of the function <f> replaced by the strings <strs>
BindGlobal( "PerfGrpReplaceFunction", function( lines, f, strs )
  local s, e, col, p, prefix, indent, suffix, comments, i, line, q, new;
  s := StartlineFunc( f );
  e := EndlineFunc( f );

  col := PositionSublist( lines[s], "function(" );
  if col = fail or PositionSublist( lines[s], "function(", col ) <> fail then
    Error( "line ", s, ": expected one function" );
  fi;

  # the keyword `end` of the function
  if e = s then
    p := PositionSublist( lines[e], "end", col );
  else
    p := PositionSublist( lines[e], "end" );
  fi;
  while p <> fail and not ( ( p = 1 or PerfGrpIsSepChar( lines[e][p-1] ) ) and
      ( p + 2 = Length( lines[e] ) or PerfGrpIsSepChar( lines[e][p+3] ) ) ) do
    p := PositionSublist( lines[e], "end", p );
  od;
  if p = fail then
    Error( "line ", e, ": end of function not found" );
  fi;

  prefix := lines[s]{ [ 1 .. col - 1 ] };
  i := PositionProperty( prefix, c -> c <> ' ' );
  if i = fail then
    indent := prefix;
  else
    indent := prefix{ [ 1 .. i - 1 ] };
  fi;
  suffix := lines[e]{ [ p + 3 .. Length( lines[e] ) ] };

  # comments inside the function are kept, after the last string
  comments := [];
  for i in [ s .. e ] do
    line := lines[i];
    if i = e then
      line := line{ [ 1 .. p - 1 ] };
    fi;
    if i = s then
      line := line{ [ col .. Length( line ) ] };
    fi;
    q := Position( line, '#' );
    if q <> fail then
      Add( comments, line{ [ q .. Length( line ) ] } );
    fi;
  od;

  strs := List( strs, x -> Concatenation( "\"", x, "\"" ) );
  if s = e and comments = [] then
    new := [ Concatenation( prefix, "[", JoinStringsWithSeparator( strs, "," ),
                            "]", suffix ) ];
  else
    new := List( strs, x -> Concatenation( indent, " ", x ) );
    new[1] := Concatenation( prefix, "[", strs[1] );
    for i in [ 1 .. Length( new ) - 1 ] do
      Add( new[i], ',' );
    od;
    if comments = [] then
      Append( new[ Length( new ) ], Concatenation( "]", suffix ) );
    else
      Append( new, List( comments, x -> Concatenation( indent, " ", x ) ) );
      Add( new, Concatenation( indent, "]", suffix ) );
    fi;
  fi;

  return Concatenation( lines{ [ 1 .. s - 1 ] }, new,
                        lines{ [ e + 1 .. Length( lines ) ] } );
end );

# compare the entries <old> with <new>, read from the converted file
BindGlobal( "PerfGrpCheckEntries", function( old, new )
  local j, a, b, gens, H, h, g;
  if Length( old ) <> Length( new ) then
    Error( "entry count differs" );
  fi;
  for j in [ 1 .. Length( old ) ] do
    a := old[j];
    b := new[j];
    if not ( IsList( a ) and Length( a ) > 0 and IsList( a[1] ) and
             Length( a[1] ) >= 3 and IsFunction( a[1][3] ) ) then
      if a <> b then
        Error( "entry ", j, " differs" );
      fi;
      continue;
    fi;

    if a{ [ 2 .. Length( a ) ] } <> b{ [ 2 .. Length( b ) ] } or
       Length( a[1] ) <> Length( b[1] ) or
       a[1]{ [ 1, 2 ] } <> b[1]{ [ 1, 2 ] } or
       a[1]{ [ 4 .. Length( a[1] ) ] } <> b[1]{ [ 4 .. Length( b[1] ) ] } or
       not ( IsFunction( b[1][3] ) or
             ( IsList( b[1][3] ) and ForAll( b[1][3], IsString ) ) ) then
      Error( "entry ", j, " differs outside the words" );
    fi;

    # the generators themselves, then inverses at an offset in a larger free
    # group, then with the identity among them (as PerfectSubdirectProduct)
    gens := GeneratorsOfGroup( FreeGroup( List( a[1][2], c -> [ c ] ) ) );
    H := FreeGroup( Length( gens ) + 2 );
    h := List( [ 1 .. Length( gens ) ],
               k -> GeneratorsOfGroup( H )[ k + 2 ]^-1 );
    for g in [ gens, h,
               Concatenation( [ One( H ) ], h{ [ 2 .. Length( h ) ] } ) ] do
      if CallFuncList( a[1][3], g ) <> PerfGrpWords( b[1], g ) then
        Error( "entry ", j, ": words differ" );
      fi;
    od;
  od;
end );

BindGlobal( "PerfGrpConvertFile", function( infile, outfile )
  local text, trail, lines, before, idx, entries, funcs, skipped, words, f,
        h, note, i;

  text := StringFile( infile );
  if text = fail then
    Error( "cannot read ", infile );
  fi;
  # SplitString drops a trailing empty field, so keep trailing newlines aside
  trail := PerfGrpTrailingNewlines( text );
  text := text{ [ 1 .. Length( text ) - trail ] };
  lines := SplitString( text, "\n" );
  if JoinStringsWithSeparator( lines, "\n" ) <> text then
    Error( "cannot split ", infile, " into lines" );
  fi;

  # read the old data, and find the entries this file defines
  before := ShallowCopy( PERFGRP );
  Read( infile );
  idx := Filtered( [ 1 .. Length( PERFGRP ) ], i -> IsBound( PERFGRP[i] ) and
    not ( IsBound( before[i] ) and IsIdenticalObj( before[i], PERFGRP[i] ) ) );
  entries := List( idx, i -> PERFGRP[i] );

  funcs := [];
  skipped := 0;
  for i in Concatenation( entries ) do
    if IsList( i ) and Length( i ) > 0 and IsList( i[1] ) and
       Length( i[1] ) >= 3 and IsFunction( i[1][3] ) then
      if FilenameFunc( i[1][3] ) <> infile then
        Error( "function from another file" );
      fi;
      words := PerfGrpEncodeWords( i[1] );
      if words = fail then
        skipped := skipped + 1;
      else
        Add( funcs, [ i[1][3], List( words, l -> JoinStringsWithSeparator(
                                   List( l, PerfGrpWordString ), " " ) ) ] );
      fi;
    fi;
  od;
  if funcs = [] then
    Print( infile, ": nothing to convert, ", skipped, " entries skipped\n" );
    return;
  fi;
  SortBy( funcs, x -> StartlineFunc( x[1] ) );
  for i in [ 2 .. Length( funcs ) ] do
    if StartlineFunc( funcs[i][1] ) <= EndlineFunc( funcs[i-1][1] ) then
      Error( "functions overlap" );
    fi;
  od;

  # from the last function backwards, so that line numbers stay valid
  for f in Reversed( funcs ) do
    lines := PerfGrpReplaceFunction( lines, f[1], f[2] );
  od;

  # point readers of the file to the format
  h := PositionProperty( lines, l -> Length( l ) = 0 or l[1] <> '#' ) - 1;
  note := "##  Words are written as strings, see PerfGrpWords in gap/perf.gi.";
  if lines[h] = "##" then
    lines := Concatenation( lines{ [ 1 .. h ] }, [ note, "##" ],
                            lines{ [ h + 1 .. Length( lines ) ] } );
  else
    lines := Concatenation( lines{ [ 1 .. h ] }, [ "##", note ],
                            lines{ [ h + 1 .. Length( lines ) ] } );
  fi;

  text := Concatenation( JoinStringsWithSeparator( lines, "\n" ),
                         ListWithIdenticalEntries( trail, '\n' ) );
  if FileString( outfile, text ) = fail then
    Error( "cannot write ", outfile );
  fi;

  Read( outfile );
  PerfGrpCheckEntries( Concatenation( entries ),
                       Concatenation( List( idx, i -> PERFGRP[i] ) ) );
  Print( infile, ": converted ", Length( funcs ), " functions, ",
         skipped, " entries skipped\n" );
end );
