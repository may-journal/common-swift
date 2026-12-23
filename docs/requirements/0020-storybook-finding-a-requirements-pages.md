# 0020 Finding a requirement's pages in Storybook

## Why

Testers check an app requirement by requirement, so the catalog lists each requirement's pages together, in acceptance order.

## Measurement

requirements whose pages sit in one group

-

requirements with pages in the catalog

## Requirements

1. A group joins pages from two files
   1. GIVEN App maintainer declares one requirement's pages in two files
      1. WHEN I open that requirement's group
         1. THEN it shows both pages
         2. THEN it shows them under the requirement's number
         3. THEN it shows them under the requirement's title
2. Next follows acceptance order
   1. GIVEN App maintainer has a later acceptance's page in a file that sorts first
      1. WHEN I choose Next on the earlier page
         1. THEN the later acceptance's page shows
3. A launch argument opens a group
   1. GIVEN App maintainer ships a Debug build
      1. WHEN I launch it with `--storybook` naming a group's title
         1. THEN the group's pages show side by side
4. Groups without titles
   1. GIVEN App maintainer ships a build without the StorybookHistory plugin
      1. WHEN I look over the catalog's groups
         1. THEN each group is titled by its number alone
5. Doc titles
   1. GIVEN App maintainer has a repo of requirement docs
      1. WHEN the StorybookHistory tool reads it
         1. THEN it records each doc's title by its number
6. Gherkin blocks
   1. GIVEN App maintainer has a doc of SCENARIOs in a fenced Gherkin block
   2. GIVEN with CRLF line endings or not
      1. WHEN the StorybookHistory tool reads it
         1. THEN each THEN line takes the AND lines under it
7. Numbered acceptances
   1. GIVEN App maintainer has a doc of numbered items
      1. WHEN the StorybookHistory tool reads it
         1. THEN each acceptance records its first THEN line
         2. THEN a doc whose title has no number gives none
         3. THEN each doc numbers its own
         4. THEN a fence or subheading drops no item
8. Nested pages
   1. GIVEN App maintainer names a page by one WHEN's full ID
      1. WHEN the catalog sorts it
         1. THEN WHEN 10 follows WHEN 9
         2. THEN its heading has its acceptance's name
         3. THEN a build without docs heads it by ID
         4. THEN its card shows its own THEN lines
