---
title: History
classes: wide
permalink: "/docs/history/"
excerpt: Change log of enhancements and bug fixes made to the theme.
sidebar:
  nav: docs
last_modified_at: '2026-11-29T10:31:32+00:00'
last_modified_at: '2026-10-09T16:31:57+08:00'
toc: false
---

<!--
  Sourced from CHANGELOG.md
  See Rakefile `task :changelog` for details
-->

{% raw %}
For the history of Minimal Mistakes before this fork, see [CHANGELOG.upstream.md](CHANGELOG.upstream.md).

## Unreleased

## 0.1.0

Initial release of Minimal Improvements, based on the Minimal Mistakes 4.27.3 development tree.
- Change link color mixing in notices to use `$text-color` [#5527](https://github.com/mmistakes/minimal-mistakes/issues/5527)

### Bug Fixes

- Fix `.page__content :first-child` from #5103 removes the top margin of nested first children. [#5538](https://github.com/mmistakes/minimal-mistakes/issues/5538)

## [4.28.1](https://github.com/mmistakes/minimal-mistakes/releases/tag/4.28.1)

### Enhancements

- Respect custom parameters in yiq-contrast-color function [#5453](https://github.com/mmistakes/minimal-mistakes/issues/5453)
- Allow specifying `rtl` in both page and layout [#5460](https://github.com/mmistakes/minimal-mistakes/issues/5460)
- Add title attribute to video iframes for accessibility [#5471](https://github.com/mmistakes/minimal-mistakes/issues/5471)
- Silence "Sass @import rules are deprecated" warning
- Allow per-post or per-collection `date_format` values. [#5477](https://github.com/mmistakes/minimal-mistakes/issues/5477)
- Replace inline style `padding-left` with `padding-inline-start` for RTL support [#5480](https://github.com/mmistakes/minimal-mistakes/issues/5480)

### Bug Fixes

- Fix animations to pass Lighthouse. [#5494](https://github.com/mmistakes/minimal-mistakes/issues/5494)

### Documentation & Maintenance

- Update /docs/javascript/ to reflect changes in `0b8b523`
- Update bad-pr.yml script from ubuntu-slim to ubuntu-latest [#5483](https://github.com/mmistakes/minimal-mistakes/issues/5483)
- Use relative paths for README images [#5488](https://github.com/mmistakes/minimal-mistakes/issues/5488)

## [4.28.0](https://github.com/mmistakes/minimal-mistakes/releases/tag/4.28.0)

### Enhancements

- Updated Traditional Chinese translation [#5250](https://github.com/mmistakes/minimal-mistakes/issues/5250)
- Add built-in support for jekyll-gfm-admonitions [#5312](https://github.com/mmistakes/minimal-mistakes/issues/5312)
- Add Latte and Mocha skins from Catppuccin project [#5341](https://github.com/mmistakes/minimal-mistakes/issues/5341)
- Add support for Swetrix, a GDPR-compliant analytics provider [#5344](https://github.com/mmistakes/minimal-mistakes/issues/5344)
- Support resolving `ui-text` using `page.locale` when available [#5439](https://github.com/mmistakes/minimal-mistakes/issues/5439)
- Add `aria-label` to all nav elements for WCAG compliance [#5442](https://github.com/mmistakes/minimal-mistakes/issues/5442)
- Add IndieWeb microformat support and configurable footer `rel` attribute [#5443](https://github.com/mmistakes/minimal-mistakes/issues/5443)
- Add `og:image:alt` and `twitter:image:alt` support [#5444](https://github.com/mmistakes/minimal-mistakes/issues/5444)
- Add `fediverse:creator` meta tag for link preview attribution [#5445](https://github.com/mmistakes/minimal-mistakes/issues/5445)
- Update hardcoded icon classes for Font Awesome 6 [#5446](https://github.com/mmistakes/minimal-mistakes/issues/5446)
- Add missing brand-color rules for newer social platforms [#5447](https://github.com/mmistakes/minimal-mistakes/issues/5447)
- Add custom sidebar content hook [#5448](https://github.com/mmistakes/minimal-mistakes/issues/5448)
- Add config toggle to suppress taxonomy display on posts [#5449](https://github.com/mmistakes/minimal-mistakes/issues/5449)
- Minor changes to the PR auto labeling GitHub Actions workflow

Special thanks to @bexelbie for their contributions in this release.

### Bug Fixes

- Fix some social icon colors and missing Korean translations [#5103](https://github.com/mmistakes/minimal-mistakes/issues/5103)

### Added

- Read-only WordPress comment provider with support for threaded historical comments.
- WordPress comments are visible in local development builds as well as production.

### Changed

- Independent theme name, package metadata and version numbering.
- Updated footer attribution and links to Minimal Improvements.
- Retained compatibility with existing Minimal Mistakes configuration and analytics providers.
{% endraw %}
