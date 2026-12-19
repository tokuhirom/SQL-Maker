use strict;
use warnings;
use utf8;
use Test::More;
use SQL::Maker;
use SQL::Maker::Condition;

subtest 'hashref condition with more than one key' => sub {
    my $cond = SQL::Maker::Condition->new(quote_char => '`', name_sep => '.');
    eval { $cond->add(foo => { '>' => 1, '<' => 5 }) };
    like $@, qr/exactly one key/;

    eval { $cond->add(foo => {}) };
    like $@, qr/exactly one key/, 'empty hashref';

    # Use -and to combine several operators on one column.
    $cond->add(foo => [ -and => { '>' => 1 }, { '<' => 5 } ]);
    is $cond->as_sql, '((`foo` > ?) AND (`foo` < ?))';
    is_deeply [ $cond->bind ], [ 1, 5 ];
};

subtest 'sort direction' => sub {
    my $builder = SQL::Maker->new(driver => 'mysql', new_line => ' ');

    for my $dir ('ASC', 'DESC', 'asc', 'desc', 'DESC NULLS LAST', 'ASC NULLS FIRST', 'NULLS LAST') {
        my $stmt = $builder->new_select->add_select('id')->add_from('foo');
        $stmt->add_order_by(id => $dir);
        is $stmt->as_sql, "SELECT `id` FROM `foo` ORDER BY `id` $dir", "order by $dir";
    }

    my $stmt = $builder->new_select->add_select('id')->add_from('foo');
    eval { $stmt->add_order_by(id => 'DESC, (SELECT 1)') };
    like $@, qr/unsupported sort direction/, 'add_order_by';

    eval { $stmt->add_group_by(id => 'DESC; SELECT 1') };
    like $@, qr/unsupported sort direction/, 'add_group_by';

    eval { $builder->select(foo => ['id'], {}, { order_by => { id => 'DOWN' } }) };
    like $@, qr/unsupported sort direction/, 'select with order_by hashref';

    # Raw SQL is still accepted as a scalar ref or a plain string.
    my ($sql) = $builder->select(foo => ['id'], {}, { order_by => 'id DESC, name ASC' });
    is $sql, 'SELECT `id` FROM `foo` ORDER BY id DESC, name ASC';
};

done_testing;
