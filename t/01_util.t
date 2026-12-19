use strict;
use warnings;
use utf8;
use Test::More;
use SQL::Maker::Util;

is SQL::Maker::Util::quote_identifier('foo.*', '`', '.'), '`foo`.*';
is SQL::Maker::Util::quote_identifier('foo.bar', '`', '.'), '`foo`.`bar`';
is SQL::Maker::Util::quote_identifier('fo`o', '`', '.'), '`fo``o`', 'quote char in a name is doubled';
is SQL::Maker::Util::quote_identifier('a"b.c', '"', '.'), '"a""b"."c"';
is SQL::Maker::Util::quote_identifier('foo.bar', '', '.'), 'foo.bar', 'empty quote char';

done_testing;
