---
title: "Upgrading"
permalink: /docs/upgrading/
excerpt: "Update a Minimal Improvements site while preserving its customisations."
last_modified_at: 2026-12-21
toc: true
---

## Stable releases

Version 1.0.0 is the first stable Minimal Improvements release. Documented
configuration, layouts and extension points remain compatible across 1.x.
Intentional breaking changes require a new major version; compatible features
use minor releases and fixes use patch releases. Existing legacy names remain
supported as described below.

## Remote theme

Choose a version from the [Minimal Improvements releases](https://github.com/davorg/minimal-improvements/releases)
and update the pin in `_config.yml`:

```yaml
remote_theme: davorg/minimal-improvements@v{{ site.data.theme.version }}
```

Read the [changelog]({{ "/docs/history/" | relative_url }}) for configuration or
behaviour changes. Build and preview your site before deploying it. To roll
back, restore the previous tag and rebuild. A commit SHA can also be used after
`@`; `@main` follows development and does not pin a release.

Commit and push your updated configuration to trigger your site's normal
build. You can check the theme version in the copyright banner at the top of
the generated HTML, CSS and JavaScript.

## Local theme development

The gem is not published to RubyGems. If you develop against a local source
checkout, update that checkout and rebuild your site using its configured
local dependency. `gem update minimal-mistakes-jekyll` updates the upstream
theme, not Minimal Improvements.

## Use Git

If you copied or forked theme source, keep your site's changes in Git before
bringing in updates. Check your remotes with `git remote -v`. A theme remote
can point to:

```sh
git remote add upstream https://github.com/davorg/minimal-improvements.git
git fetch upstream
```

Review the changes before merging a release tag or `upstream/main` into your
site. Resolve any conflicts while preserving your custom files.

## Update files manually

You can also compare your source with a
[release archive](https://github.com/davorg/minimal-improvements/releases).
Review changes in `_layouts`, `_includes`, `_sass` and `assets` before replacing
files. Keep your site's `_config.yml`, navigation, UI text, content and custom
assets, applying relevant new settings rather than overwriting them wholesale.

## Existing names and customisations

The `minimal_mistakes_skin` setting and inherited `minimal-mistakes` Sass paths
remain supported for existing sites. The preferred skin setting is now
`minimal_improvements_skin`; it takes precedence when both names are set.
The default skin remains `default` when neither is set.

For new stylesheet entry points, use `minimal-improvements` and
`minimal-improvements/skins/...`. Existing partial overrides under
`_sass/minimal-mistakes/` are still used. Put additional site rules in
`_sass/minimal-improvements/_custom.scss` to avoid copying the entry point.
