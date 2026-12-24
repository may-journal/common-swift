### 2026.12.24.1505

> A new page's ID in the Storybook sidebar stays readable when the app's accent color is nearly white.

- Fix: a new page's ID is black on an accent too pale for white text.
- Fix: a selected row's ID is black too, where the pale accent sat on a white chip.
- Chore: Fitness can run every package's Swift tests on a Mac, which `requirements.testCommand` now names.
- Test: requirement 0025 covers the ID on a pale accent and on a deeper one.
