# 0022 Showing a requirement's words in Storybook

## Why

A page shows the words of the requirement it proves, read from the doc. So nobody types them twice, and a tester sees when a page and its doc disagree.

## Measurement

pages that draw their branches from the docs

-

pages that show a requirement's branches

## Requirements

1. A branch shows the doc's words
   1. GIVEN App maintainer names a branch by its ID alone
      1. WHEN I open that page
         1. THEN it shows the branch's ID
         2. THEN it shows its WHEN line
         3. THEN it shows its THEN lines with links as link text
         4. THEN it shows the content
2. An unknown ID says so
   1. GIVEN App maintainer names a branch the docs lack
      1. WHEN I open that page
         1. THEN it says the ID is not in the docs
         2. THEN it shows the content
3. A left out branch says so
   1. GIVEN App maintainer ships a page of branches out of order
   2. GIVEN which leaves one out
      1. WHEN I open that page
         1. THEN its branches follow the doc's order
         2. THEN the missing branch says it has no content
4. A build without docs warns
   1. GIVEN App maintainer ships a build without the StorybookHistory plugin
      1. WHEN I open a page naming a branch
         1. THEN it says the build has no docs
         2. THEN it shows the content
5. Branch IDs count each WHEN
   1. GIVEN App maintainer has a doc of numbered items
   2. GIVEN App maintainer has a doc of Gherkin scenarios
      1. WHEN I build the app with the plugin
         1. THEN each WHEN is numbered through its acceptance
         2. THEN GIVENs sharing a WHEN share its ID
         3. THEN each records its WHEN and THEN lines
         4. THEN each acceptance records its name
6. A build reads the docs on disk
   1. GIVEN App maintainer has a doc changed since its commit
   2. GIVEN App maintainer has a shallow clone
   3. GIVEN App maintainer has a folder without git
      1. WHEN I build the app
         1. THEN its branches are the ones on disk
7. Groups take the titles on disk
   1. GIVEN App maintainer ships docs renamed since their commit
      1. WHEN I look over the catalog's groups
         1. THEN each shows its doc's title on disk
