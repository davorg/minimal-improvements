---
title: "Contributing"
permalink: /docs/contributing/
excerpt: "Contribute fixes, features and documentation to Minimal Improvements."
last_modified_at: 2026-12-21
---

Report bugs and propose features in the [Minimal Improvements issue tracker](https://github.com/davorg/minimal-improvements/issues).
For questions, use this repository's [discussions](https://github.com/davorg/minimal-improvements/discussions)
or [Jekyll Talk](https://talk.jekyllrb.com/) for general Jekyll help.

Include the theme release or commit, Jekyll and Ruby versions, relevant configuration,
and a reproducible example when reporting a problem. Avoid sharing credentials.

## Pull requests

1. Create a branch from `main` in this repository or your fork.
2. Make the change, including documentation and relevant rendering checks.
3. Run the applicable checks in `.github/workflows/build.yml` and build the test site.
4. Open a pull request describing the resulting behaviour and validation.

The `docs` directory contains the documentation and demo site; `test` contains
fixtures and rendering checks. Keep site-specific content in consumer repositories.

Minimal Improvements is based on Minimal Mistakes. Preserve upstream copyright,
licence notices and third-party credits when editing inherited code.
