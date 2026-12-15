### 2026.12.03.0900

> Storybook badges date acceptances from requirement docs that number their GIVEN, WHEN and THEN items.

- Fix: the StorybookHistory tool reads numbered acceptances under Requirements, so may-photos and may-calendar get badges.
- Fix: a `#` line in a code fence no longer ends Requirements, and an untitled doc gives none.
- Fix: each doc numbers its own acceptances, a subheading keeps Requirements open, and CRLF docs keep their titles.
- Test: requirement 0020.7 reads an excerpt of may-photos' 0001-grid.md.
- Docs: requirement 0020.7 states the numbered format the tool reads.
