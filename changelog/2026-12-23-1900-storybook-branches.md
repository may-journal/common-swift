### 2026.12.23.1900

> A Storybook page names a requirement branch by its ID, and Storybook draws the doc's own words above it.

- Feat: `StorybookBranches` and `StorybookBranch` draw each branch's ID, WHEN line and THEN lines, and say when an ID or its content is missing.
- Feat: the StorybookHistory plugin also bundles the docs on disk, so a renamed or new doc shows before its commit.
- Fix: a page whose acceptance is new or reworded since its commit says "Not committed yet" and drops its old badge.
- Fix: a page with no committed test or code says so, and "No git history" shows only in a build without one.
- Test: requirements 0022 and 0023 cover the branches, the titles and pages without an age.
