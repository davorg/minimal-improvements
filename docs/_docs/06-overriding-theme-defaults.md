---
title: "Overriding Theme Defaults"
permalink: /docs/overriding-theme-defaults/
excerpt: "Override layouts, includes and stylesheets supplied by Minimal Improvements."
last_modified_at: 2026-12-21
---

When using a remote theme, its layouts, includes, stylesheets and other assets
are downloaded during the build. They do not need to be stored in your site.

Each of these files can be modified, but you'll need to copy the default version into your project first. For example, if you wanted to modify the default [`single` layout](https://github.com/davorg/minimal-improvements/blob/main/_layouts/single.html), you'd start by copying it to `_layouts/single.html`.

**ProTip**: Browse the [theme source](https://github.com/davorg/minimal-improvements)
at the release tag your site uses, and copy only the files you need to override.
For a local development gem, `bundle info minimal-improvements-jekyll` shows its path.
{: .notice--info}

Jekyll will use the files in your project first before falling back to the default versions of the theme. It exhibits this behavior with files in the following folders:

```
/assets
/_layouts
/_includes
/_sass
```

Copy `_data/navigation.yml` or `_data/ui-text.yml` into your site when customising
navigation or translations. Loading theme data automatically depends on your
build's plugins; explicitly supplied site data takes precedence.

For more information on customizing the theme's [stylesheets]({{ "/docs/stylesheets/" | relative_url }}) and [JavaScript]({{ "/docs/javascript/" | relative_url }}), see the appropriate pages.
