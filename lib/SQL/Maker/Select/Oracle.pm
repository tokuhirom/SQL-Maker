package SQL::Maker::Select::Oracle;
use strict;
use warnings;
use parent qw(SQL::Maker::Select);

## Oracle doesn't have the LIMIT clause.
sub as_sql_limit {
    return '';
}

## Override as_sql to emulate the LIMIT clause.
sub as_sql {
    my $stmt   = shift;
    my $limit  = $stmt->{limit};
    my $offset = $stmt->{offset};

    # Same checks as SQL::Maker::Select#as_sql_limit.
    if (defined $limit) {
        die "Non-numerics in limit clause ($limit)" if $limit =~ /\D/;
        $limit = int $limit;
    }
    $offset = int $offset if defined $offset;

    if (defined $limit && defined $offset) {
        $stmt->add_select( \"ROW_NUMBER() OVER (ORDER BY 1) R" );
    }

    my $sql = $stmt->SUPER::as_sql(@_);

    if (defined $limit) {
        $sql = "SELECT * FROM ( $sql ) WHERE ";
        if (defined $offset) {
            $sql = $sql . " R BETWEEN $offset + 1 AND $limit + $offset";
        } else {
            $sql = $sql . " rownum <= $limit";
        }
    }
    return $sql;
}

'base code from Data::ObjectDriver::SQL::Oracle';
