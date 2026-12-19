use strict;
use warnings;
use Test::More;
use SQL::Maker::Select::Oracle;

sub sel {
    SQL::Maker::Select::Oracle->new( new_line => q{ } )
        ->add_select('foo')
        ->add_from('user');
}

is sel()->limit(10)->offset(20)->as_sql,
    'SELECT foo FROM user OFFSET 20 ROWS FETCH NEXT 10 ROWS ONLY',
    'limit + offset';

is sel()->limit(10)->as_sql,
    'SELECT foo FROM user OFFSET 0 ROWS FETCH NEXT 10 ROWS ONLY',
    'limit only';

is sel()->add_order_by(foo => 'DESC')->limit(10)->offset(20)->as_sql,
    'SELECT foo FROM user ORDER BY foo DESC OFFSET 20 ROWS FETCH NEXT 10 ROWS ONLY',
    'after ORDER BY';

is sel()->offset(20)->as_sql, 'SELECT foo FROM user', 'offset without limit is ignored, as in SQL::Maker::Select';

{
    my $sel = sel()->limit(10);
    is $sel->as_sql, $sel->as_sql, 'as_sql can be called twice';
}

{
    eval { sel()->limit('10 OR 1=1')->as_sql };
    like $@, qr/Non-numerics in limit clause/, 'limit must be a number';
}

{
    local $SIG{__WARN__} = sub {};
    like sel()->limit(10)->offset('5 OR 1=1')->as_sql, qr/OFFSET 5 ROWS FETCH NEXT 10 ROWS ONLY\z/,
        'offset is converted to an integer';
}

done_testing;
