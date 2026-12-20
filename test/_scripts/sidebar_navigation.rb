require "fileutils"
require "jekyll"
require "tmpdir"
require "yaml"

Dir.mktmpdir("minimal-sidebar-") do |directory|
  source = File.join(directory, "source")
  destination = File.join(directory, "site")
  FileUtils.mkdir_p(File.join(source, "_data"))
  File.write(File.join(source, "_data", "navigation.yml"), <<~YAML)
    chapters:
      - title: Introduction
        url: /introduction/
      - title: Details
        children:
          - title: Checklist
            url: /checklist/
      - title: External
        url: https://example.org/introduction/
  YAML

  expected_current = { "introduction" => ["/guide/introduction/"], "checklist" => ["/guide/checklist/"], "about" => [] }
  expected_current.each_key do |name|
    front_matter = {
      "title" => name, "layout" => "single", "permalink" => "/#{name}/",
      "sidebar" => { "nav" => "chapters" }
    }
    File.write(File.join(source, "#{name}.html"), front_matter.to_yaml + "---\nPage content\n")
  end

  settings = Jekyll.configuration(
    "config" => [], "source" => source, "destination" => destination,
    "theme" => "minimal-improvements-jekyll", "plugins" => ["jekyll-include-cache"],
    "baseurl" => "/guide", "quiet" => true
  )
  Jekyll::Site.new(settings).process

  expected_current.each do |name, expected|
    html = File.read(File.join(destination, name, "index.html"))
    sidebar = html[/<nav class="nav__list">.*?<\/nav>/m] or raise "Missing sidebar on #{name}"
    current = sidebar.scan(/<a href="([^"]+)" class="active" aria-current="page">/).flatten
    raise "Expected current links #{expected.inspect} on #{name}, got #{current.inspect}" unless current == expected
    raise "Unexpected current-page attributes on #{name}" unless sidebar.scan('aria-current="page"').size == expected.size
    raise "External link missing on #{name}" unless sidebar.include?('<a href="https://example.org/introduction/">')
  end
end

puts "Sidebar current-page checks passed."
