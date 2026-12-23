### 2026.12.23.1900

> A Storybook page names a requirement branch by its ID, and Storybook draws the doc's own words above it.

- Feat: `StorybookBranches` and `StorybookBranch` draw each branch's ID, WHEN line and THEN lines, and say when an ID or its content is missing.
- Feat: the StorybookHistory plugin also bundles `storybook-requirements.json`, read from the docs on disk without git.
- Fix: the catalog titles each requirement from its doc on disk, so a renamed or new doc shows before it is committed.
- Test: requirement 0022 covers the branches and the titles.
