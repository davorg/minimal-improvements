require "fileutils"
require "cgi"
require "jekyll"
require "tmpdir"
require "yaml"

def render_head(head: {}, baseurl: "/preview")
  Dir.mktmpdir("minimal-head-icons-") do |directory|
    source = File.join(directory, "source")
    destination = File.join(directory, "site")
    FileUtils.mkdir_p(File.join(source, "_includes", "head"))
    File.write(File.join(source, "_includes", "head", "custom.html"), '<meta name="custom-hook" content="retained">')
    File.write(File.join(source, "index.html"), "---\nlayout: single\n---\nContent")
    settings = Jekyll.configuration(
      "config" => [], "source" => source, "destination" => destination,
      "theme" => "minimal-improvements-jekyll", "quiet" => true,
      "plugins" => ["jekyll-include-cache"], "baseurl" => baseurl, "head" => head
    )
    Jekyll::Site.new(settings).process
    File.read(File.join(destination, "index.html"))[/<head>(.*?)<\/head>/m, 1]
  end
end

def icon_links(head)
  attributes(head, "link").select { |node| %w[icon apple-touch-icon mask-icon manifest].include?(node["rel"]) }
end

def attributes(head, tag)
  head.scan(/<#{tag}\b([^>]*)>/).flatten.map do |text|
    text.scan(/([\w-]+)="([^"]*)"/).to_h.transform_values { |value| CGI.unescapeHTML(value) }
  end
end

def meta(head, name)
  attributes(head, "meta").find { |node| node["name"] == name }
end

default_head = render_head
raise "Unconfigured icons rendered" unless icon_links(default_head).empty?
raise "Unconfigured theme colour rendered" if meta(default_head, "theme-color")

options = {
  "icons" => [
    { "url" => "/favicon.ico", "type" => "image/x-icon" },
    { "url" => "/apple-touch-icon.png", "rel" => "apple-touch-icon", "sizes" => "180x180" },
    { "url" => "icons/favicon-32.png", "sizes" => "32x32", "type" => "image/png" },
    { "url" => "/mask.svg", "rel" => "mask-icon", "color" => "#123456" },
    { "url" => "https://cdn.example.test/icon.svg?v=1&size=32", "media" => '(prefers-color-scheme: dark)' },
    { "url" => "//cdn.example.test/icon.png" },
    { "url" => "/quote.svg", "sizes" => 'any" data-bad="injected' },
    { "url" => "" }, { "url" => "  " }, { "sizes" => "16x16" }
  ],
  "manifest" => "/site.webmanifest", "theme_color" => "#abcdef"
}
head = render_head(head: options)
links = icon_links(head)
expected = ["/preview/favicon.ico", "/preview/apple-touch-icon.png", "/preview/icons/favicon-32.png",
            "/preview/mask.svg", "https://cdn.example.test/icon.svg?v=1&size=32",
            "//cdn.example.test/icon.png", "/preview/quote.svg", "/preview/site.webmanifest"]
raise "Incorrect icon URLs: #{links.map { |node| node['href'] }.inspect}" unless links.map { |node| node["href"] } == expected
raise "Icon attributes missing" unless links[0]["type"] == "image/x-icon" && links[1]["sizes"] == "180x180" &&
                                       links[3]["color"] == "#123456" && links[4]["media"] == '(prefers-color-scheme: dark)'
raise "Attribute escaping failed" unless links[6]["sizes"] == 'any" data-bad="injected' && !links[6].key?("data-bad")
raise "Theme colour missing" unless meta(head, "theme-color")["content"] == "#abcdef"
raise "Custom head hook lost" unless meta(head, "custom-hook")["content"] == "retained"

root = render_head(head: { "icons" => [{ "url" => "/favicon.ico" }] }, baseurl: "")
raise "Root-hosted URL incorrect" unless icon_links(root).first["href"] == "/favicon.ico"
blank = render_head(head: { "icons" => [{ "url" => false }], "manifest" => "  ", "theme_color" => "" })
raise "Blank options rendered tags" unless icon_links(blank).empty? && !meta(blank, "theme-color")
external = render_head(head: { "manifest" => "https://cdn.example.test/site.webmanifest?v=1&x=2" })
raise "Absolute manifest URL changed" unless icon_links(external).first["href"] == "https://cdn.example.test/site.webmanifest?v=1&x=2"

puts "Head icon and manifest checks passed."
