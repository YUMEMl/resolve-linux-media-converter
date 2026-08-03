# Contributing

Bug reports and small, focused pull requests are welcome. Before submitting a
change:

1. Run `shellcheck` on the shell scripts.
2. Run `./tests/smoke-test.sh`.
3. Confirm that the source media is not modified.
4. Avoid attaching copyrighted or private media to issues.

Changes to the output codec should include a reason and a Resolve-side import
test when possible. FFprobe output is useful, but redact personal paths first.
