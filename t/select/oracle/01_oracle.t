use strict;
use warnings;
use Test::More;
use SQL::Maker::Select::Oracle;

my $sel = SQL::Maker::Select::Oracle->new( new_line => q{ } )
                                      ->add_select('foo')
                                      ->add_from('user')
                                      ->limit(10)
                                      ->offset(20);

is $sel->as_sql, 'SELECT * FROM ( SELECT foo, ROW_NUMBER() OVER (ORDER BY 1) R FROM user ) WHERE  R BETWEEN 20 + 1 AND 10 + 20';

{
    my $sel = SQL::Maker::Select::Oracle->new( new_line => q{ } )
        ->add_select('foo')->add_from('user')->limit(10);
    is $sel->as_sql, 'SELECT * FROM ( SELECT foo FROM user ) WHERE  rownum <= 10', 'limit only';
}

{
    my $sel = SQL::Maker::Select::Oracle->new( new_line => q{ } )
        ->add_select('foo')->add_from('user')->limit('10 OR 1=1');
    eval { $sel->as_sql };
    like $@, qr/Non-numerics in limit clause/, 'limit must be a number';
}

{
    local $SIG{__WARN__} = sub {};
    my $sel = SQL::Maker::Select::Oracle->new( new_line => q{ } )
        ->add_select('foo')->add_from('user')->limit(10)->offset('5 OR 1=1');
    like $sel->as_sql, qr/R BETWEEN 5 \+ 1 AND 10 \+ 5\z/, 'offset is converted to an integer';
}

done_testing;

