---
title: "Working with Collections"
permalink: /docs/collections/
excerpt: "Suggestions and Front Matter defaults for working with collections."
last_modified_at: 2018-03-20T16:00:02-04:00
---

Collections like posts and pages work as you'd expect. If you're new to them be sure to read [Jekyll's documentation](https://jekyllrb.com/docs/collections/).

The theme has been built with collections in mind and you will find [several examples]({{ "/collection-archive/" | relative_url }}) on the demo site ([portfolio]({{ "/portfolio/" | relative_url }}), [recipes]({{ "/recipes/" | relative_url }}), [pets]({{ "/pets/" | relative_url }})). 

**Collections in the Wild:** This set of documentation is also [built as a collection](https://github.com/{{ site.repository }}/blob/master/docs/_docs/) if you're looking for a fully fleshed out example to inspect.
{: .notice--info}

---

A popular use case for collections is to build a portfolio section as part of one's personal site. Let's quickly walk through the steps to do that.

**Step 1:** Configure the portfolio collection by adding the following to `_config.yml`.

```yaml
collections:
  portfolio:
    output: true
    permalink: /:collection/:path/
```

These settings essentially say output `index.html` files for each portfolio document in `_portfolio` at `_site/portfolio/<document-filename>/`.

Just like posts and pages you'll probably want to set some defaults for the Front Matter:

```yaml
defaults:
  # _portfolio
  - scope:
      path: ""
      type: portfolio
    values:
      layout: single
      author_profile: false
      share: true
```

Now make a portfolio.md file in the '_pages' folder.

```yaml
---
title: Portfolio
layout: collection
permalink: /portfolio/
collection: portfolio
entries_layout: grid
classes: wide
---
```

And then create portfolio content like [`_portfolio/foo-bar-website.md`](https://github.com/{{ site.repository }}/blob/master/docs/_portfolio/foo-bar-website.md), to end up with something like this.

![portfolio collection example]({{ "/assets/images/mm-portfolio-collection-example.jpg" | relative_url }})

## Previous and next document links

The `single` layout shows previous and next links when Jekyll supplies neighbouring
documents. To hide them for a collection, set `post_pagination: false` in its
front matter defaults:

```yaml
defaults:
  - scope:
      path: ""
      type: portfolio
    values:
      layout: single
      post_pagination: false
```

An individual document can override that default with `post_pagination: true`,
or hide its own links with `post_pagination: false`. When the setting is absent,
navigation behaves as before. This option also applies to posts, and is
independent of numbered pagination on home and archive pages.

## Entries by author

Use the `documents-collection.html` include to show posts by an author on a team
profile. Pass the author key used in the posts' `author` front matter, rather
than their display name from `_data/authors.yml`:

{% raw %}
```liquid
{% include documents-collection.html collection="posts" author="dave" type="list" %}
```
{% endraw %}

The optional `author` filter also works with an explicit list of entries and
with the existing sorting and rendering options:

{% raw %}
```liquid
{% include documents-collection.html entries=site.posts author=page.author sort_by="title" sort_order="reverse" type="grid" %}
```
{% endraw %}

Without `author`, all eligible entries are shown as before. Hidden documents
remain excluded. The filter matches the `author` field; it does not resolve
display names or search the separate `authors` field.
