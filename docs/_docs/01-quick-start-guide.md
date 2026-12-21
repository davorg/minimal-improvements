---
title: "Quick-Start Guide"
permalink: /docs/quick-start-guide/
excerpt: "Install and configure Minimal Improvements for a Jekyll site."
last_modified_at: 2026-12-21
redirect_from:
  - /theme-setup/
toc: true
---

Minimal Improvements is a Jekyll theme based on [Minimal Mistakes](https://github.com/mmistakes/minimal-mistakes).
Use a tagged remote theme release for a new or existing site. A separate
RubyGems package has not yet been published.

## Installing the theme

### Remote theme method

1. Install the theme's plugins alongside Jekyll in your site's `Gemfile`:

   ```ruby
   source "https://rubygems.org"
   gem "jekyll", ">= 3.7", "< 5.0"
   gem "jekyll-remote-theme"
   gem "jekyll-include-cache"
   ```

   If your site uses `github-pages`, keep that gem in place of `jekyll` and
   retain any other plugins your site needs.

2. Configure the theme in `_config.yml`:

   ```yaml
   remote_theme: davorg/minimal-improvements@v{{ site.data.theme.version }}
   plugins:
     - jekyll-remote-theme
     - jekyll-include-cache
   ```

   Remove any competing `theme:` or `remote_theme:` setting. Merge the plugin
   list with your existing list rather than replacing plugins you still use.

3. Run `bundle install`, then `bundle exec jekyll serve` to preview your site.

Pin to a [release tag](https://github.com/davorg/minimal-improvements/releases)
for reproducible builds. Use `davorg/minimal-improvements@main` only when you
want the development version.

### Gem-based method

The theme gem builds for local development but is not published to RubyGems.
Use the remote theme method above for an ordinary site. Theme contributors can
clone [this repository](https://github.com/davorg/minimal-improvements), run
`bundle install`, then build the bundled test site:

```sh
bundle exec jekyll build --source test --config test/_config.yml
```

## Setup your site

Keep your posts, pages, collections, data and assets. Use the theme's
[configuration example](https://github.com/davorg/minimal-improvements/blob/main/_config.yml)
as a reference, updating `title`, `url`, `baseurl` and author information for your
site. See [Configuration]({{ "/docs/configuration/" | relative_url }}) for the
available settings.

Create an `index.html` with front matter such as:

```yaml
---
layout: home
---
```

Use `layout: single` for posts and ordinary pages, or set it through
[front matter defaults]({{ "/docs/configuration/#front-matter-defaults" | relative_url }}).
The [home layout guide]({{ "/docs/layouts/#home-page-layout" | relative_url }})
explains pagination, featured posts, cards and unpaginated post limits.

Custom navigation belongs in `_data/navigation.yml`. Copy the theme's
[UI text file](https://github.com/davorg/minimal-improvements/blob/main/_data/ui-text.yml)
into your site if your build does not load theme data automatically or you need
to customise translations.

## Migrating from Minimal Mistakes

Change the remote theme pin to Minimal Improvements and keep your existing
configuration and content. The `minimal_mistakes_skin` setting and
`minimal-mistakes` Sass imports remain supported. New sites can use
`minimal_improvements_skin` and the `minimal-improvements` Sass entry point.

Local layouts and includes override theme files. Review those overrides before
removing any: keep custom behaviour and assets, and remove only copies that the
theme can now supply. Additional CSS can usually move to
`_sass/minimal-improvements/_custom.scss`; see
[Stylesheets]({{ "/docs/stylesheets/" | relative_url }}).

## Working from a source copy

For extensive changes, [download](https://github.com/davorg/minimal-improvements/archive/refs/heads/main.zip)
or fork this repository. The `/docs` and `/test` folders are theme examples,
not content for your own site. Replace the theme-development `Gemfile` with your
site's dependencies before removing `minimal-improvements-jekyll.gemspec`.
Keep licence and attribution notices when redistributing theme code.
