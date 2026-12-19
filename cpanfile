requires 'perl', '5.024000';

requires 'Class::Accessor::Lite', '0.05';
requires 'DBI';
requires 'Module::Load';
requires 'parent';
requires 'Scalar::Util';
requires 'SQL::QueryMaker';

on test => sub {
    requires 'Test::More', '0.98';
    requires 'Test::Requires';
    suggests 'DateTime';
    suggests 'DBD::SQLite';
    requires 'Tie::IxHash';
    requires 'Clone';
};

# Test::Requires fails instead of skipping under RELEASE_TESTING (minil
# release), so authors need the optional test modules installed.
on develop => sub {
    requires 'DateTime';
    requires 'DBD::SQLite';
};
