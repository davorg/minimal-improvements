require "jekyll"
require "tmpdir"
require "yaml"

def check(condition, message)
  raise message unless condition
end

def render_footers(footer: {}, pages: { "index" => {} }, config: {})
  Dir.mktmpdir("minimal-footer-") do |directory|
    source = File.join(directory, "source")
    destination = File.join(directory, "site")
    Dir.mkdir(source)
    Dir.mkdir(File.join(source, "_includes"))
    File.write(File.join(source, "_includes", "notice.html"), "<p>{{ page.title }} ({{ include.locale }})</p>")
    File.write(File.join(source, "_includes", "blank.html"), "\n  \n")
    pages.each do |name, settings|
      front_matter = { "layout" => "single", "title" => name }.merge(settings)
      File.write(File.join(source, "#{name}.html"), front_matter.to_yaml + "---\nBody")
    end
    settings = Jekyll.configuration(
      {
        "config" => [], "source" => source, "destination" => destination,
        "theme" => "minimal-improvements-jekyll", "quiet" => true,
        "plugins" => ["jekyll-include-cache"], "locale" => "en-US",
        "atom_feed" => { "hide" => true }, "footer" => footer
      }.merge(config)
    )
    Jekyll::Site.new(settings).process
    pages.keys.to_h do |name|
      html = File.read(File.join(destination, "#{name}.html"))
      [name, html[/<footer>.*?<\/footer>/m]]
    end
  end
end

notice_class = "page__footer-notice"
check(!render_footers.fetch("index").include?(notice_class), "Unconfigured footer should have no notice")
check(!render_footers(footer: { "notice" => false }).fetch("index").include?(notice_class), "Disabled site notice rendered")
check(!render_footers(footer: { "notice" => { "content" => "Hidden", "enabled" => false } })
        .fetch("index").include?(notice_class), "Disabled site mapping rendered")
check(render_footers(footer: { "notice" => "No links" }).fetch("index").include?("<p>No links</p>"),
      "A notice must render when links and the feed are hidden")

footer = { "notice" => "<Plain> & text", "links" => [{ "label" => "Contact", "url" => "/contact/" }] }
pages = {
  "index" => {},
  "markdown" => { "footer_notice" => { "format" => "markdown", "content" => "See [privacy](/privacy/).",
                                       "placement" => "before_links", "class" => 'legal compact"quote' } },
  "html" => { "footer_notice" => { "format" => "html", "content" => "<small>Custom HTML</small>",
                                   "placement" => "after_copyright" } },
  "off" => { "footer_notice" => false },
  "blank" => { "footer_notice" => "   " },
  "empty-include" => { "footer_notice" => { "include" => "blank.html" } },
  "fallback" => { "footer_notice" => { "content" => "Fallback", "placement" => "unknown", "format" => "unknown" } }
}
rendered = render_footers(footer: footer, pages: pages)
plain = rendered.fetch("index")
check(plain.include?("<p>&lt;Plain&gt; &amp; text</p>"), "Plain text should be escaped")
check(plain.index("page__footer-follow") < plain.index(notice_class) &&
      plain.index(notice_class) < plain.index("page__footer-copyright"), "Default placement should follow the links")
markdown = rendered.fetch("markdown")
check(markdown.include?('<a href="/privacy/">privacy</a>'), "Markdown link missing")
check(markdown.include?('class="page__footer-notice legal compact&quot;quote"'), "Additional classes should be escaped")
check(markdown.index(notice_class) < markdown.index("page__footer-follow"), "Notice should precede links")
html = rendered.fetch("html")
check(html.include?("<small>Custom HTML</small>"), "Trusted HTML should render directly")
check(html.index("page__footer-copyright") < html.index(notice_class), "Notice should follow copyright")
%w[off blank empty-include].each do |name|
  check(!rendered.fetch(name).include?(notice_class), "#{name} should omit the notice wrapper")
end
fallback = rendered.fetch("fallback")
check(fallback.include?("<p>Fallback</p>") && fallback.index("page__footer-follow") < fallback.index(notice_class),
      "Unknown format and placement should use defaults")

shared = { "notice" => { "include" => "notice.html", "content" => "Ignored" } }
rendered = render_footers(footer: shared, pages: { "first" => {}, "second" => { "locale" => "fr-FR" } })
check(rendered.fetch("first").include?("<p>first (en-US)</p>"), "Include lacks page or locale")
check(rendered.fetch("second").include?("<p>second (fr-FR)</p>"), "Include should render separately for each page")
check(rendered.values.none? { |html| html.include?("Ignored") }, "Include should take precedence over content")
defaults = [{ "scope" => { "path" => "scoped.html" }, "values" => { "footer_notice" => "Section notice" } }]
rendered = render_footers(footer: { "notice" => "Site notice" }, pages: { "index" => {}, "scoped" => {} },
                          config: { "defaults" => defaults })
check(rendered.fetch("index").include?("<p>Site notice</p>"), "Scoped defaults should leave other pages alone")
check(rendered.fetch("scoped").include?("<p>Section notice</p>"), "Front matter default should replace the site notice")
puts "Footer notice rendering checks passed."
