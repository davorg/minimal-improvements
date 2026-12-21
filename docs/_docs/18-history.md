---
title: History
classes: wide
permalink: "/docs/history/"
excerpt: Change log of enhancements and bug fixes made to the theme.
sidebar:
  nav: docs
last_modified_at: '2026-12-21T11:41:43+00:00'
toc: false
---

<!--
  Sourced from CHANGELOG.md
  See Rakefile `task :changelog` for details
-->

{% raw %}
For the upstream history of Minimal Mistakes, see [CHANGELOG.upstream.md](https://github.com/davorg/minimal-improvements/blob/main/CHANGELOG.upstream.md).

## Unreleased

## 1.0.0 - 2026-12-21

First stable release of Minimal Improvements. Existing configuration, Sass imports
and site overrides remain supported.

### Added

- Optional `post_pagination: false` front matter setting to hide previous and next document links, including collection-wide defaults.
- Optional `author` filter for the `documents-collection.html` include, for named collections and supplied entries.
- Optional `_sass/minimal-improvements/_custom.scss` site stylesheet hook, loaded after the skin and theme with theme variables available.
- Configurable icon, web manifest and theme-colour links through `head.icons`, `head.manifest` and `head.theme_color`.
- Optional `home.post_limit` for unpaginated homepages and a configurable `home.archive_link` below the posts.
- Preferred `minimal_improvements_skin` setting and `minimal-improvements` Sass entry points, with existing settings, imports and site overrides retained.

### Changed

- Updated current installation, upgrade and contribution guides, support links, and demo identity for Minimal Improvements. Upstream credits and historical documentation retain their original attribution.

## 0.6.2 - 2026-12-20

### Fixed

- Highlight the current page in top-level sidebar links and add `aria-current="page"` to current links at both levels.

## 0.6.1 - 2026-12-20

### Added

- Optional footer notices with text, Markdown, HTML, or include content, configurable placement, and page-level overrides.

## 0.6.0 - 2026-12-20

### Added

- Optional AdSense head loader and configurable ad units via the `adsense.html` include.
- Ordered social sharing services configurable for the site or an individual page.

## 0.5.0 - 2026-12-11

### Added

- Optional thumbnails in list entries via `list_teasers`, using `header.teaser`,
  `header.image` or the site-wide `teaser` fallback. Thumbnails are responsive,
  consistently cropped and loaded lazily.

## 0.4.2 - 2026-12-11

### Fixed

- Generate short featured-post excerpts when missing or when Jekyll's automatic
  excerpt contains the whole article, including imported HTML posts.

## 0.4.1 - 2026-12-11

### Fixed

- Put the date and reading time on separate lines in homepage cards.
- Require GitHub Pages 232 or later for the docs to avoid obsolete CommonMarker
  dependencies on newer Ubuntu runners.
- Use bundled images in sidebar examples instead of external placeholders.

## 0.4.0 - 2026-12-11

### Added

- Optional featured latest post and configurable cards on the first homepage
  page via `home.feature_latest` and `home.card_count`.

### Changed

- Increased the default pagination page size from 5 to 10.

## 0.3.0 - 2026-12-10

### Added

- HTML sidebar blocks via optional `html` and `include` fields for inline HTML
  or files from `_includes`, including iframe embeds.

### Fixed

- Explicitly depend on `bigdecimal` so Liquid loads on Ruby 3.4 and later.
- Documentation installation examples now reference Minimal Improvements releases.
- The documentation site now uses the local Minimal Improvements theme.

## 0.2.0 - 2026-11-29

### Added

- Catppuccin Latte and Catppuccin Mocha skins.
- Swetrix analytics support.
- Per-page locale and date format configuration.
- Fediverse creator metadata.
- Alternative text for Open Graph and Twitter Card images.
- Optional `rel` attributes on footer links.
- Option to hide category and tag lists on posts.
- Custom sidebar include.

### Changed

- Synchronised with upstream Minimal Mistakes 4.28.1, incorporating
  45 upstream commits.
- Updated to Font Awesome 6.
- Improved accessibility, right-to-left language support and animations.
- Reduced Sass deprecation warning noise during builds.
- Updated upstream copyright acknowledgements.

### Fixed

- Incorporated upstream bug fixes through Minimal Mistakes 4.28.1.

### Breaking changes

- The `rtl: true` configuration setting has been replaced by
  `direction: rtl`. Update existing site configurations if applicable.

## 0.1.0

Initial release of Minimal Improvements, based on the Minimal Mistakes 4.27.3 development tree.

### Added

- Read-only WordPress comment provider with support for threaded historical comments.
- WordPress comments are visible in local development builds as well as production.

### Changed

- Independent theme name, package metadata and version numbering.
- Updated footer attribution and links to Minimal Improvements.
- Retained compatibility with existing Minimal Mistakes configuration and analytics providers.
{% endraw %}
