package SQL::Maker::Util;
use strict;
use warnings;
use utf8;

sub quote_identifier {
    my ($label, $quote_char, $name_sep) = @_;

    return $label if $label eq '*';
    return $label unless $name_sep;
    return join $name_sep, map {
        $_ eq '*' ? $_ : _quote_part($_, $quote_char)
    } split /\Q$name_sep\E/, $label;
}

# Wrap a name in the quote character. A quote character inside the name is
# written twice, which is how SQL represents it in a quoted identifier.
sub _quote_part {
    my ($part, $quote_char) = @_;
    return $part unless defined $quote_char && length $quote_char;
    (my $escaped = $part) =~ s/\Q$quote_char\E/$quote_char$quote_char/g;
    return $quote_char . $escaped . $quote_char;
}

1;

