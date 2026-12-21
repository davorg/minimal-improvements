# Minimal Improvements

Minimal Improvements is an independently developed fork of [Minimal Mistakes](https://github.com/mmistakes/minimal-mistakes), the flexible Jekyll theme created by Michael Rose.

Initially based on the upstream 4.27.3 development tree, and now incorporating all upstream changes through Minimal Mistakes 4.28.1, it began as part of the migration of [Perl Hacks](https://perlhacks.com/) from WordPress to Jekyll using [wp2jekyll](https://github.com/davorg/wp2jekyll). The aim is to retain the strengths of Minimal Mistakes while introducing incremental improvements, initially for migrated WordPress sites and eventually for more general use.

## Installation

Use the remote theme method with Jekyll and the `jekyll-remote-theme` and `jekyll-include-cache` plugins installed and enabled:

```yaml
remote_theme: davorg/minimal-improvements@v1.0.0
plugins:
  - jekyll-remote-theme
  - jekyll-include-cache
```

Keep any other plugins your site needs. Remove an existing `theme:` or competing `remote_theme:` setting. The main branch is currently a development version.

Versioned releases are available from the [GitHub releases page](https://github.com/davorg/minimal-improvements/releases). We recommend pinning your site to a specific release rather than tracking the development branch (`main`).

Version 1.0.0 is the first stable Minimal Improvements release. Documented
configuration, layouts and extension points remain compatible across 1.x;
intentional breaking changes require a new major version. Existing legacy skin
settings and Sass imports remain supported.

Most existing Minimal Mistakes configuration and layouts remain applicable. See
the [Minimal Improvements quick-start guide](docs/_docs/01-quick-start-guide.md).
A separate RubyGems package is not yet provided.

## Historical WordPress comments

Enable the built-in read-only WordPress comments provider:

```yaml
comments:
  provider: wordpress
```

Imported posts and pages should have `comments: true` and a numeric `wordpress_id` in their front matter. The converter writes historical comments to `_data/comments/ID.yml`, where ID is the WordPress post or page ID. Each entry contains an ID, parent ID, author, URL, date, content and nesting depth, in depth-first order.

The theme displays these comments with their original IDs, dates and reply indentation (capped at five levels). It works in local previews as well as production. Comment HTML is deliberately escaped until safe HTML sanitisation is available. No new comment submission mechanism is provided by this provider. Existing Minimal Mistakes providers, including custom, remain available.

When migrating an existing site, remove any local comments include that overrides the theme's implementation and any redundant WordPress comment CSS.

## Raw HTML sidebar blocks

Add an `html` field to an existing sidebar block to embed adverts, forms or other
HTML without Markdown processing:

```yaml
sidebar:
  - title: "Adverts"
    html: |
      <iframe title="ALI book advert" src="https://ads.davecross.co.uk/client/alisow" style="width: 90%; aspect-ratio: 16 / 7; border: 0;"></iframe>
```

Set this in a page's front matter, or under `defaults[].values` in `_config.yml`
to share it across pages. Page-specific `sidebar` lists replace the default;
`sidebar: []` removes the blocks on that page. Blocks also work with
`author_profile: false`. See the [sidebar documentation](docs/_docs/10-layouts.md#raw-html-sidebar-blocks)
for a complete defaults example. Liquid expressions inside `html` are not
evaluated.

To load an HTML file instead, save it as `_includes/adverts.html` in your site
and reference it with `include`:

```yaml
sidebar:
  - title: "Adverts"
    include: adverts.html
```

Included files can also contain Liquid code. If a block has both `html` and
`include`, the inline HTML appears first, followed by the included file.

## Homepage feature and cards

Highlight the latest post and display the following posts as cards by adding
this to `_config.yml`:

```yaml
home:
  feature_latest: true
  card_count: 3
paginate: 10
```

The first page shows one featured post, three cards and six normal entries.
Later pages keep the normal layout. Both presentation options are off by default
and can be enabled independently. The feature uses `header.image`; cards prefer
`header.teaser` and fall back to `header.image` or the site teaser. Posts without
images still show their text. The feature uses an existing `excerpt:` summary
or automatically generates a short opening paragraph, capped at 75 words, when
the excerpt is missing or contains the whole article. No extra front matter is
needed for new posts. See the [home layout documentation](docs/_docs/10-layouts.md#featured-latest-post-and-cards).

The default page size is now 10; existing sites with an explicit `paginate`
setting retain their chosen size.

For an unpaginated homepage, set `home.post_limit: 10`.
Optional `home.archive_link.url` and `home.archive_link.label` settings add a
link below the posts. The limit counts featured posts, cards and list entries
together, and is ignored when pagination is active. See the
[homepage limit documentation](docs/_docs/10-layouts.md#homepage-post-limit-and-archive-link).

## Thumbnails in post lists

Enable thumbnails beside homepage and archive list entries in `_config.yml`:

```yaml
list_teasers: true
teaser: /assets/images/default-teaser.jpg # optional; supply your own image
```

Images are chosen from `header.teaser`, then `header.image`, then the site's
`teaser`. Without an available image, the entry keeps its usual text layout.
Thumbnails are consistently cropped, responsive and loaded lazily. This option
is off by default. See the [list thumbnail documentation](docs/_docs/10-layouts.md#thumbnails-in-list-entries).

## Sharing and AdSense

Choose the sharing buttons with `share_services: [facebook, linkedin, bluesky]`.
The order follows the list. Keep `share: true` on pages that should show the
buttons. See the [sharing documentation](docs/_docs/10-layouts.md#social-sharing-links).

Set `adsense.client` to your publisher ID to load the AdSense script in
production. Use the `adsense.html` include to place individual ad units.
See the [AdSense configuration guide](docs/_docs/05-configuration.md#google-adsense).

## Footer notice

Add `footer.notice` in `_config.yml` to display a legal or attribution notice.
Use a plain string or configure its content format, placement, and CSS classes.
Pages can replace or hide the site notice. See the
[footer notice configuration guide](docs/_docs/05-configuration.md#footer-notice).

## Icons and web manifest

Configure `head.icons`, `head.manifest` and `head.theme_color` to use your own
favicon, Apple touch icon and manifest assets. Local links respect `baseurl`.
See the [icon configuration guide](docs/_docs/05-configuration.md#icons-and-web-manifest).

## Site customization

Choose a skin with `minimal_improvements_skin`. The legacy
`minimal_mistakes_skin` setting remains supported; the new name takes precedence
when both are set. New Sass entry points can import `minimal-improvements` and
`minimal-improvements/skins/SKIN`. Existing `minimal-mistakes` imports and partial
overrides continue to work. See the [upgrade guide](docs/_docs/04-upgrading.md#existing-names-and-customisations).

Add site CSS rules in `_sass/minimal-improvements/_custom.scss` to use the theme's
stylesheet entry point and selected skin without copying `main.scss`. Theme
variables are available in the hook. See the
[stylesheet documentation](docs/_docs/16-stylesheets.md#adding-site-styles).

Set `post_pagination: false` in front matter or collection defaults to hide
previous and next document links without affecting numbered homepage pagination.
See the [collection navigation guide](docs/_docs/13-collections.md#previous-and-next-document-links).

Pass `author="author-key"` to `documents-collection.html` to filter a named
collection or supplied entries by author. See the
[author filter documentation](docs/_docs/13-collections.md#entries-by-author).

## Development and contributions

Report issues and propose changes in the [Minimal Improvements repository](https://github.com/davorg/minimal-improvements). Branch from main. The upstream test site and development tooling are retained for now.

## Credits and licence

Minimal Improvements retains the original MIT licence and upstream attribution. The following credits and third-party notices are inherited from Minimal Mistakes.

## Credits

### Creator

**Michael Rose**

- <https://mademistakes.com>
- <https://twitter.com/mmistakes>
- <https://github.com/mmistakes>

### Icons + Demo Images:

- [The Noun Project](https://thenounproject.com) - Garrett Knoll, Arthur Shlain, and [tracy tam](https://thenounproject.com/tracytam)
- [Font Awesome](http://fontawesome.io/)
- [Unsplash](https://unsplash.com/)

### Other:

- [Jekyll](http://jekyllrb.com/)
- [jQuery](http://jquery.com/)
- [Susy](http://susy.oddbird.net/)
- [Breakpoint](http://breakpoint-sass.com/)
- [Magnific Popup](http://dimsemenov.com/plugins/magnific-popup/)
- [FitVids.JS](http://fitvidsjs.com/)
- [GreedyNav.js](https://github.com/lukejacksonn/GreedyNav)
- [Smooth Scroll](https://github.com/cferdinandi/smooth-scroll)
- [Gumshoe](https://github.com/cferdinandi/gumshoe)
- [jQuery throttle / debounce](http://benalman.com/projects/jquery-throttle-debounce-plugin/)
- [Lunr](http://lunrjs.com)
- [Clipboard.js](https://clipboardjs.com)

## License

The MIT License (MIT)

Copyright (c) 2013-2024 Michael Rose and contributors

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.

Minimal Mistakes incorporates icons from [The Noun Project](https://thenounproject.com/) 
creators Garrett Knoll, Arthur Shlain, and tracy tam.
Icons are distributed under Creative Commons Attribution 3.0 United States (CC BY 3.0 US).

Minimal Mistakes incorporates [Font Awesome](http://fontawesome.io/),
Copyright (c) 2017 Dave Gandy.
Font Awesome is distributed under the terms of the [SIL OFL 1.1](http://scripts.sil.org/OFL) 
and [MIT License](http://opensource.org/licenses/MIT).

Minimal Mistakes incorporates photographs from [Unsplash](https://unsplash.com).

Minimal Mistakes incorporates [Susy](http://susy.oddbird.net/),
Copyright (c) 2017, Miriam Eric Suzanne.
Susy is distributed under the terms of the [BSD 3-clause "New" or "Revised" License](https://opensource.org/licenses/BSD-3-Clause).

Minimal Mistakes incorporates [Breakpoint](http://breakpoint-sass.com/).
Breakpoint is distributed under the terms of the [MIT/GPL Licenses](http://opensource.org/licenses/MIT).

Minimal Mistakes incorporates [FitVids.js](https://github.com/davatron5000/FitVids.js/),
Copyright (c) 2013 Dave Rubert and Chris Coyier.
FitVids is distributed under the terms of the [WTFPL License](http://www.wtfpl.net/).

Minimal Mistakes incorporates [Magnific Popup](http://dimsemenov.com/plugins/magnific-popup/),
Copyright (c) 2014-2016 Dmitry Semenov, http://dimsemenov.com.
Magnific Popup is distributed under the terms of the MIT License.

Minimal Mistakes incorporates [Smooth Scroll](http://github.com/cferdinandi/smooth-scroll),
Copyright (c) 2019 Chris Ferdinandi.
Smooth Scroll is distributed under the terms of the [MIT License](http://opensource.org/licenses/MIT).

Minimal Mistakes incorporates [Gumshoejs](http://github.com/cferdinandi/gumshoe),
Copyright (c) 2019 Chris Ferdinandi.
Gumshoejs is distributed under the terms of the [MIT License](http://opensource.org/licenses/MIT).

Minimal Mistakes incorporates [jQuery throttle / debounce](http://benalman.com/projects/jquery-throttle-debounce-plugin/),
Copyright (c) 2010 "Cowboy" Ben Alman.
jQuery throttle / debounce is distributed under the terms of the [MIT License](http://opensource.org/licenses/MIT).

Minimal Mistakes incorporates [GreedyNav.js](https://github.com/lukejacksonn/GreedyNav),
Copyright (c) 2015 Luke Jackson.
GreedyNav.js is distributed under the terms of the [MIT License](http://opensource.org/licenses/MIT).

Minimal Mistakes incorporates [Jekyll Group-By-Array](https://github.com/mushishi78/jekyll-group-by-array),
Copyright (c) 2015 Max White <mushishi78@gmail.com>.
Jekyll Group-By-Array is distributed under the terms of the [MIT License](http://opensource.org/licenses/MIT).

Minimal Mistakes incorporates [@allejo's Pure Liquid Jekyll Table of Contents](https://allejo.io/blog/a-jekyll-toc-in-liquid-only/),
Copyright (c) 2017 Vladimir Jimenez.
Pure Liquid Jekyll Table of Contents is distributed under the terms of the [MIT License](http://opensource.org/licenses/MIT).

Minimal Mistakes incorporates [Lunr](http://lunrjs.com),
Copyright (c) 2018 Oliver Nightingale.
Lunr is distributed under the terms of the [MIT License](http://opensource.org/licenses/MIT).

Minimal Mistakes incorporates [clipboard.js](https://clipboardjs.com/),
Copyright (c) 2021 Zeno Rocha.
Clipboard.js is distributed under the terms of the [MIT License](https://opensource.org/licenses/MIT).
