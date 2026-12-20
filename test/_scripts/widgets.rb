require "cgi"
require "jekyll"
require "tmpdir"
require "uri"
require "yaml"

def check(condition, message)
  raise message unless condition
end

def render_widgets(config: {}, environment: "production")
  previous_env = ENV["JEKYLL_ENV"]
  ENV["JEKYLL_ENV"] = environment

  Dir.mktmpdir("minimal-widgets-") do |directory|
    source = File.join(directory, "source")
    destination = File.join(directory, "site")
    Dir.mkdir(source)
    pages = {
      "index" => {},
      "page-services" => { "share_services" => %w[bluesky x bluesky unknown] },
      "no-services" => { "share_services" => [] },
      "unknown-service" => { "share_services" => ["unknown"] },
      "no-sharing" => { "share" => false },
      "no-ads" => { "adsense" => false },
      "explicit-widget" => { "share" => false },
    }
    units = <<~LIQUID
      {% include adsense.html unit="sidebar" full_width_responsive=false %}
      {% include adsense.html slot="987" format=false full_width_responsive="omit" class="fixed" style="display:inline-block;width:320px;height:50px" %}
      {% include adsense.html slot="456" %}
      {% include adsense.html unit="unknown" %}
    LIQUID
    pages.each do |name, settings|
      front_matter = { "layout" => "single", "title" => "Café & news", "share" => true }.merge(settings)
      body = name == "explicit-widget" ? "{% include social-share.html services=page.widget_services %}" : units
      front_matter["widget_services"] = ["facebook"] if name == "explicit-widget"
      File.write(File.join(source, "#{name}.html"), front_matter.to_yaml + "---\n#{body}")
    end

    settings = Jekyll.configuration(
      {
        "config" => [], "source" => source, "destination" => destination,
        "theme" => "minimal-improvements-jekyll", "quiet" => true,
        "plugins" => ["jekyll-include-cache"], "url" => "https://example.test", "baseurl" => "/preview",
        "twitter" => { "username" => "widget_test" }
      }.merge(config)
    )
    Jekyll::Site.new(settings).process
    pages.keys.to_h { |name| [name, File.read(File.join(destination, "#{name}.html"))] }
  end
ensure
  ENV["JEKYLL_ENV"] = previous_env
end

def service_buttons(html)
  html.scan(/<a href="[^"]+" class="btn btn--([a-z]+)" aria-label=/).flatten
end

def ad_units(html)
  html.scan(/<ins class="adsbygoogle\b[^>]*>/)
end

def loaders(html)
  html.scan(/<script async src="https:\/\/pagead2\.googlesyndication\.com\/pagead\/js\/adsbygoogle\.js\?client=[^"]+" crossorigin="anonymous"><\/script>/)
end

defaults = render_widgets
check(service_buttons(defaults.fetch("index")) == %w[x facebook linkedin bluesky], "Default providers or order changed")
check(defaults.values.none? { |html| html.include?("adsbygoogle") }, "AdSense must be absent without configuration")

adsense = {
  "client" => "ca-pub-0000000000000000",
  "defaults" => { "format" => "auto", "full_width_responsive" => true },
  "units" => {
    "sidebar" => { "slot" => "0123", "format" => "fluid", "layout" => "image-top",
                   "layout_key" => 'key-"quoted"', "class" => "sidebar-ad" }
  }
}
config = { "share_services" => %w[facebook linkedin bluesky], "adsense" => adsense }
pages = render_widgets(config: config)
html = pages.fetch("index")
check(service_buttons(html) == %w[facebook linkedin bluesky], "Site provider list was ignored")
check(service_buttons(pages.fetch("page-services")) == %w[bluesky x], "Page provider order or deduplication failed")
check(service_buttons(pages.fetch("explicit-widget")) == %w[facebook], "Include provider list was ignored")
%w[no-services unknown-service no-sharing].each do |name|
  check(!pages.fetch(name).include?('class="page__share"'), "#{name} should omit the share section")
end
x_href = pages.fetch("page-services")[/<a href="([^"]+)" class="btn btn--x"/, 1]
x_query = URI.decode_www_form(URI.parse(CGI.unescapeHTML(x_href)).query).to_h
check(x_query == { "via" => "widget_test", "text" => "Café & news https://example.test/preview/page-services.html" },
      "Share title, URL or X username was lost")

check(loaders(html).size == 1, "Expected one AdSense loader")
check(html.split("</head>", 2).first.include?(loaders(html).first), "Loader should appear in the head")
units = ad_units(html)
check(units.size == 3 && html.scan(/window\.adsbygoogle \|\| \[\]\)\.push\(\{\}\)/).size == 3,
      "Expected three units with one initializer each")
%w[data-ad-slot="0123" data-ad-format="fluid" data-ad-layout="image-top" data-full-width-responsive="false"].each do |attribute|
  check(units.first.include?(attribute), "Named unit missing #{attribute}")
end
check(units.first.include?('class="adsbygoogle sidebar-ad"') && units.first.include?('data-ad-layout-key="key-&quot;quoted&quot;"'),
      "Named unit class or escaped layout key is missing")
check(units[1].include?('data-ad-slot="987"') && units[1].include?('style="display:inline-block;width:320px;height:50px"') &&
      !units[1].include?("data-full-width-responsive") && !units[1].include?("data-ad-format"),
      "Inline overrides should allow fixed-size units to omit responsive parameters")
check(units.last.include?('data-ad-format="auto"') && units.last.include?('data-full-width-responsive="true"'),
      "Direct slots should inherit the site defaults")
check(loaders(pages.fetch("explicit-widget")).size == 1 && ad_units(pages.fetch("explicit-widget")).empty?,
      "The head loader should also work for pages without any explicit units")
check(!pages.fetch("no-ads").include?("adsbygoogle"), "Page-level opt-out must suppress the script and units")
check(!render_widgets(config: config, environment: "development").fetch("index").include?("adsbygoogle"),
      "Default local builds should omit AdSense")
check(!render_widgets(config: { "adsense" => adsense.merge("enabled" => false) }).fetch("index").include?("adsbygoogle"),
      "Site-level opt-out must suppress the script and units")
local = render_widgets(config: { "adsense" => adsense.merge("environments" => ["development"]) }, environment: "development")
check(loaders(local.fetch("index")).size == 1, "Configured environment should enable the loader")

puts "AdSense and sharing widget rendering checks passed."
