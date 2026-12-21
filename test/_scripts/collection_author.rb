require "fileutils"
require "jekyll"
require "tmpdir"
require "yaml"

Dir.mktmpdir("minimal-collection-author-") do |directory|
  source = File.join(directory, "source")
  destination = File.join(directory, "site")
  FileUtils.mkdir_p(File.join(source, "_posts"))
  [
    { "title" => "Zebra", "author" => "dave" },
    { "title" => "Alpha", "author" => "dave" },
    { "title" => "Other", "author" => "someone-else" },
    { "title" => "Hidden", "author" => "dave", "hidden" => true },
    { "title" => "No author" },
    { "title" => "Display name", "author" => "Dave Cross" }
  ].each_with_index do |data, index|
    data["permalink"] = "/posts/#{index}/"
    File.write(File.join(source, "_posts", "2020-01-0#{index + 1}-post.md"), data.to_yaml + "---\nContent")
  end
  examples = {
    "collection" => 'collection="posts" author="dave" sort_by="title"',
    "entries" => 'entries=site.posts author=page.author sort_by="title" sort_order="reverse" type="grid"',
    "unfiltered" => 'collection="posts"',
    "missing" => 'entries=site.posts author="nobody"'
  }
  examples.each do |name, parameters|
    File.write(File.join(source, "#{name}.html"),
               "---\nauthor: dave\n---\n{% include documents-collection.html #{parameters} %}")
  end
  settings = Jekyll.configuration(
    "config" => [], "source" => source, "destination" => destination,
    "theme" => "minimal-improvements-jekyll", "quiet" => true
  )
  Jekyll::Site.new(settings).process
  rendered = examples.keys.to_h { |name| [name, File.read(File.join(destination, "#{name}.html"))] }
  titles = ->(html) { html.scan(/<a class="u-url"[^>]*>(.*?)<\/a>/m).flatten.map(&:strip) }
  raise "Collection filter or ordering failed" unless titles.call(rendered.fetch("collection")) == %w[Alpha Zebra]
  raise "Supplied entries filter or ordering failed" unless titles.call(rendered.fetch("entries")) == %w[Zebra Alpha]
  raise "Grid rendering lost" unless rendered.fetch("entries").scan('class="grid__item"').size == 2
  raise "Unfiltered entries changed" unless titles.call(rendered.fetch("unfiltered")) == ["Display name", "No author", "Other", "Alpha", "Zebra"]
  raise "Empty author result rendered entries" unless titles.call(rendered.fetch("missing")).empty?
  raise "Hidden entries leaked" if rendered.values.any? { |html| html.include?('>Hidden<') }
end

puts "Collection author filtering checks passed."
