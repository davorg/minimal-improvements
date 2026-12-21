require "fileutils"
require "jekyll"
require "tmpdir"
require "yaml"

Dir.mktmpdir("minimal-post-navigation-") do |directory|
  source = File.join(directory, "source")
  destination = File.join(directory, "site")
  %w[_guides _posts].each { |name| FileUtils.mkdir_p(File.join(source, name)) }

  %w[first middle last].each_with_index do |name, index|
    data = { "title" => name, "permalink" => "/guides/#{name}/" }
    data["post_pagination"] = true if name == "middle"
    File.write(File.join(source, "_guides", "#{index}-#{name}.md"), data.to_yaml + "---\nGuide content")
  end
  3.times do |index|
    data = { "title" => "Post #{index}", "layout" => "single" }
    data["post_pagination"] = false if index == 1
    File.write(File.join(source, "_posts", "2020-01-0#{index + 1}-post.md"), data.to_yaml + "---\nPost content")
  end
  File.write(File.join(source, "index.html"), "---\nlayout: home\n---\n")
  settings = Jekyll.configuration(
    "config" => [], "source" => source, "destination" => destination,
    "theme" => "minimal-improvements-jekyll", "quiet" => true,
    "plugins" => %w[jekyll-include-cache jekyll-paginate], "paginate" => 1,
    "paginate_path" => "/page:num/", "baseurl" => "/preview",
    "collections" => { "guides" => { "output" => true } },
    "defaults" => [
      { "scope" => { "path" => "", "type" => "guides" },
        "values" => { "layout" => "single", "post_pagination" => false } }
    ]
  )
  site = Jekyll::Site.new(settings)
  site.process

  site.collections.fetch("guides").docs.each do |document|
    html = File.read(document.destination(destination))
    expected = document.data.fetch("title") == "middle"
    raise "Incorrect navigation for #{document.path}" unless html.include?('<nav class="pagination"') == expected
    if expected
      raise "Collection neighbours missing" unless html.include?('href="/preview/guides/first/"') &&
                                                    html.include?('href="/preview/guides/last/"')
    end
  end
  site.posts.docs.each do |document|
    html = File.read(document.destination(destination))
    expected = document.data["post_pagination"] != false
    raise "Incorrect navigation for #{document.path}" unless html.include?('<nav class="pagination"') == expected
  end
  homepage = File.read(File.join(destination, "index.html"))
  raise "Homepage pagination affected" unless homepage.include?('href="/preview/page2/"')
end

puts "Post and collection navigation checks passed."
