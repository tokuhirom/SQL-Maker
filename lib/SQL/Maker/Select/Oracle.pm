package SQL::Maker::Select::Oracle;
use strict;
use warnings;
use parent qw(SQL::Maker::Select);

# Oracle (12c or later) uses the SQL standard row limiting clause instead of
# LIMIT. It is applied after ORDER BY, so paging follows the given order.
sub as_sql_limit {
    my $self = shift;

    my $limit = $self->{limit};
    return '' unless defined $limit;

    # Same checks as SQL::Maker::Select#as_sql_limit.
    die "Non-numerics in limit clause ($limit)" if $limit =~ /\D/;

    my $offset = $self->{offset} ? int($self->{offset}) : 0;
    return sprintf("OFFSET %d ROWS FETCH NEXT %d ROWS ONLY", $offset, $limit)
         . $self->new_line;
}

1;
__END__

=head1 NAME

SQL::Maker::Select::Oracle - SQL::Maker::Select for Oracle

=head1 DESCRIPTION

Writes C<limit> and C<offset> as C<OFFSET n ROWS FETCH NEXT m ROWS ONLY>,
which needs Oracle Database 12c or later.

=cut
