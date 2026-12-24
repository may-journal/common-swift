# 0025 Reading a new page's ID in Storybook

## Why

A new page's ID sits on a chip in the app's accent color. Each app picks its own accent, so the ID must stay readable on any of them.

## Measurement

apps whose new pages have a readable ID

-

apps with a Storybook catalog

## Requirements

1. The ID stands out from its chip
   1. GIVEN App maintainer has an app whose accent color is nearly white
   2. GIVEN App maintainer has an app with a deep accent color
      1. WHEN I look at a new page's row
         1. THEN its ID is dark on the pale chip
         2. THEN its ID is white on the deep one
