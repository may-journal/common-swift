# 0024 Reading what a page shows in Storybook

## Why

A board holds only the component, so a tester needs the words elsewhere. The doc already has them, so Storybook reads one sentence from it above the board.

## Measurement

pages with a sentence above the board

-

pages named by a requirement in the docs

## Requirements

1. One WHEN reads as a sentence
   1. GIVEN App maintainer names a page by one WHEN's full ID
      1. WHEN I look above its board
         1. THEN its WHEN and THEN lines read as one sentence
         2. THEN a link in them reads as its text
         3. THEN the Freshness panel leaves those lines out
2. A whole acceptance reads as its name
   1. GIVEN App maintainer names a page by an acceptance's ID
      1. WHEN I look above its board
         1. THEN the acceptance's name shows
3. No bar without words
   1. GIVEN App maintainer ships a build without the StorybookHistory plugin
   2. GIVEN App maintainer names a page by an ID the docs lack
      1. WHEN I look above its board
         1. THEN no sentence shows
4. A long sentence leaves room for the board
   1. GIVEN App maintainer has a WHEN whose lines fill more than half the pane
      1. WHEN I look above its board
         1. THEN the sentence takes no more than half the pane
         2. THEN the board shows below it
         3. THEN the sentence scrolls to its end
5. Search finds a sentence
   1. GIVEN App maintainer has two pages with their own sentences
      1. WHEN I search for words only one sentence has
         1. THEN the sidebar lists that page alone
