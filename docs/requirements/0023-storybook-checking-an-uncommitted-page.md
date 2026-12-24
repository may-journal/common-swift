# 0023 Checking a page before its commit in Storybook

## Why

I write a page and its requirement before I commit them. The page must look as testers will see it, and never wear a date its new words did not earn.

## Measurement

uncommitted pages that say so

-

uncommitted pages in the catalog

## Requirements

1. An uncommitted page says so
   1. GIVEN App maintainer ships a build with an acceptance added since its commit
   2. GIVEN App maintainer ships a build with an acceptance reworded since its commit
      1. WHEN I find that acceptance's page in its group
         1. THEN it says Not committed yet
         2. THEN its card shows no age
         3. THEN its panel shows the THEN line on disk
2. A preview matches the catalog
   1. GIVEN App maintainer has a page naming a branch
      1. WHEN I open it alone as a preview does
         1. THEN its lines look the same as in the catalog
3. A page with no commit to date it
   1. GIVEN App maintainer committed an acceptance without its test
   2. GIVEN its doc is at the repo's root or in the app's own folder
      1. WHEN I find its page among the others
         1. THEN it says No committed test or code
4. A build with no history
   1. GIVEN App maintainer builds from a shallow clone
      1. WHEN I look at a committed page's card
         1. THEN it says No git history
