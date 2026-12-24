### 2026.12.24.1541

> A build with the StorybookHistory plugin finishes even when the macOS file service does not answer.

- Fix: the plugin reads the docs folder itself, so it never asks the macOS file service that a build's sandbox blocks.
- Fix: the tool that writes the docs' words reads the folder the same way.
- Test: requirement 0009 builds an app in a sandbox that kills the plugin if it asks for that service.
