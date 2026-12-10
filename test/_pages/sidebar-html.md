---
title: "Layout: Raw HTML Sidebar"
permalink: /sidebar-html/
author_profile: false
sidebar:
  - title: "Adverts"
    html: |
      <iframe title="Sample book advert" srcdoc="&lt;p&gt;Book advert&lt;/p&gt;" style="width: 90%; aspect-ratio: 16 / 7; border: 0;"></iframe>
      <form action="#" method="get"><label>Email <input type="email" name="email"></label><button type="submit">Subscribe</button></form>
    include: widgets/sidebar-advert.html
  - title: "Existing content"
    text: "**Markdown** still works alongside raw HTML."
---

This page demonstrates a raw HTML sidebar with the author profile disabled.
The sample advert uses inline content so the test site needs no external adserver.
