### 2026.12.23.2355

> Each WHEN of an acceptance can have its own Storybook page, listed under the acceptance in the sidebar.

- Feat: a page named by a full ID, such as `#Preview("0001.1.2 Warning")`, sits under a heading with its acceptance's ID and name.
- Feat: pages sort by each number of their IDs, so 0001.1.10 follows 0001.1.9, also for Next and Previous.
- Feat: a nested page shows its full ID, its own WHEN's THEN lines and its acceptance's badge.
- Test: requirement 0020 covers nested pages, and 0022 the names the build bundles.
