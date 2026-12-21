---
title: "Installation"
permalink: /docs/installation/
excerpt: "Install Minimal Improvements on new and existing Jekyll sites."
last_modified_at: 2026-12-21
toc: true
---

## Install the theme

Follow the [remote theme instructions]({{ "/docs/quick-start-guide/#remote-theme-method" | relative_url }})
for new and existing sites. They use a tagged Minimal Improvements release and
the `jekyll-remote-theme` and `jekyll-include-cache` plugins. The theme is not
currently published to RubyGems; installing `minimal-mistakes-jekyll` installs
the upstream theme instead.

For extensive source changes, use a
[Minimal Improvements source archive](https://github.com/davorg/minimal-improvements/archive/refs/heads/main.zip)
or fork [the repository](https://github.com/davorg/minimal-improvements).
The `/docs` and `/test` directories contain theme examples and development
fixtures. Keep your own site's content separate from them.

## Theme migration

Keep existing posts, pages, collections, data files and assets. Review local
`_layouts`, `_includes` and stylesheet overrides because they take precedence
over the theme's files. For a site already using Minimal Mistakes, see the
[migration guide]({{ "/docs/quick-start-guide/#migrating-from-minimal-mistakes" | relative_url }}).

Use [front matter defaults]({{ "/docs/configuration/#front-matter-defaults" | relative_url }})
to assign layouts and common post options:

```yaml
defaults:
  - scope:
      path: ""
      type: posts
    values:
      layout: single
      read_time: true
      comments: true
      share: true
      related: true
```

Choose a comments provider separately if you enable comments. The
[layout documentation]({{ "/docs/layouts/" | relative_url }}) describes other
post and page settings.

## Install dependencies

Manage site dependencies with Bundler. A remote-theme site's `Gemfile` can use:

```ruby
source "https://rubygems.org"
gem "jekyll", ">= 3.7", "< 5.0"
gem "jekyll-remote-theme"
gem "jekyll-include-cache"

# Add the other plugins your site enables, for example:
gem "jekyll-paginate"
gem "jekyll-feed"
gem "jekyll-sitemap"
```

A GitHub Pages site can keep `github-pages` in place of the `jekyll` gem.
Enable the plugins you use in `_config.yml`; the remote-theme and include-cache
plugins must both be enabled. A missing include-cache plugin causes
`Unknown tag 'include_cached'` errors.

Run:

```sh
bundle install
bundle exec jekyll build
bundle exec jekyll serve
```

Use `bundle exec` so builds use the dependencies resolved in `Gemfile.lock`.
See the [Jekyll documentation](https://jekyllrb.com/docs/) for local installation
and deployment details.
