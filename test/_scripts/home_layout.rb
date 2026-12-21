require "jekyll"
require "date"
require "fileutils"
require "tmpdir"
require "yaml"

def check(condition, message)
  raise message unless condition
end

def entries(html)
  html.scan(/<div class="(home-feature|home-card|list|grid)__item">(.*?)<\/article>\s*<\/div>/m).map do |type, body|
    { type: type, id: body[/class="u-url" href="[^\"]*\/posts\/(\d+)\//, 1].to_i, body: body }
  end
end

def build_home(home: nil, count: 23, paginate: 10, hidden: false, imageless_latest: false,
               entries_layout: "list", teaser: nil, preview: false, excerpt: :fixture,
               body: "Post content.", extension: "md", excerpt_separator: "\n\n",
               list_teasers: false, archives: false)
  Dir.mktmpdir("minimal-home-") do |directory|
    source = File.join(directory, "source")
    destination = File.join(directory, "site")
    FileUtils.mkdir_p(File.join(source, "_posts"))
    FileUtils.mkdir_p(File.join(source, "images"))
    %w[lead teaser card fallback].each do |name|
      width, height = { "lead" => [1600, 600], "teaser" => [1200, 1600],
                        "card" => [1600, 900], "fallback" => [600, 600] }.fetch(name)
      File.write(File.join(source, "images", "#{name}.svg"),
                 "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"#{width}\" height=\"#{height}\" viewBox=\"0 0 #{width} #{height}\"><rect width=\"#{width}\" height=\"#{height}\" fill=\"#365f91\"/></svg>")
    end
    File.write(File.join(source, "index.html"),
               { "layout" => "home", "entries_layout" => entries_layout }.to_yaml + "---\n")
    if archives
      {
        "archive" => { "layout" => "posts" },
        "category" => { "layout" => "category", "taxonomy" => "Examples" },
        "tag" => { "layout" => "tag", "taxonomy" => "examples" },
        "direct" => { "layout" => "archive" }
      }.each do |name, data|
        data["permalink"] = "/#{name}/"
        content = name == "direct" ? '{% for post in site.posts limit:3 %}{% include archive-single.html %}{% endfor %}' : ""
        File.write(File.join(source, "#{name}.html"), data.to_yaml + "---\n#{content}\n")
      end
    end

    count.times do |index|
      id = index + 1
      date = Date.new(2020, 1, 31) - index
      data = {
        "title" => "Post #{id}", "permalink" => "/posts/#{id}/",
        "excerpt" => excerpt == :fixture ? ("Excerpt for post #{id}. " * 12) + "FULL_EXCERPT_END" : excerpt,
        "read_time" => true, "show_date" => true
      }
      data["categories"] = ["Examples"]
      data["tags"] = ["examples"]
      data.delete("excerpt") if excerpt.nil?
      data["hidden"] = true if hidden && id == 1
      data["header"] = case id
                       when 1 then { "image" => "/images/lead.svg" }
                       when 2 then { "teaser" => "/images/teaser.svg", "image" => "/images/card.svg" }
                       when 3 then { "image" => "/images/card.svg" }
                       end
      data["header"] = nil if imageless_latest && id == 1
      File.write(File.join(source, "_posts", "#{date}-post-#{id}.#{extension}"), data.to_yaml + "---\n#{body}\n")
    end
    File.write(File.join(source, "_posts", "2099-01-01-future.md"), "---\ntitle: Future post\n---\nFuture.\n")
    File.write(File.join(source, "_posts", "2021-01-01-unpublished.md"), "---\ntitle: Unpublished post\npublished: false\n---\nDraft.\n")

    config = Jekyll.configuration(
      "source" => source, "destination" => destination, "config" => [],
      "theme" => "minimal-improvements-jekyll", "quiet" => true,
      "plugins" => %w[jekyll-paginate jekyll-include-cache],
      "paginate" => paginate, "paginate_path" => "/page:num/",
      "url" => "https://example.test", "baseurl" => "/preview",
      "future" => false, "unpublished" => false,
      "excerpt_separator" => excerpt_separator,
      "home" => home, "teaser" => teaser, "disable_disk_cache" => true
    )
    config["list_teasers"] = list_teasers
    site = Jekyll::Site.new(config)
    # Remove the inherited theme default when testing without pagination.
    site.config["paginate"] = nil if paginate.nil?
    site.process
    if preview && ENV["HOME_LAYOUT_PREVIEW"]
      preview_path = ENV.fetch("HOME_LAYOUT_PREVIEW")
      preview_path = File.join(preview_path, preview) if preview.is_a?(String)
      FileUtils.mkdir_p(preview_path)
      FileUtils.cp_r(File.join(destination, "."), preview_path)
    end
    Dir.glob(File.join(destination, "{index.html,page*/index.html,archive/index.html,category/index.html,tag/index.html,direct/index.html}")).to_h do |filename|
      [filename.delete_prefix(destination + "/"), File.read(filename)]
    end
  end
end

def first_page(pages)
  entries(pages.fetch("index.html"))
end

def check_pagination(pages, expected_ids)
  names = pages.keys.select { |name| name == "index.html" || name.match?(/\Apage\d+\/index.html\z/) }
  names.sort_by! { |name| name == "index.html" ? 1 : name[/page(\d+)/, 1].to_i }
  actual_ids = names.flat_map { |name| entries(pages.fetch(name)).map { |entry| entry[:id] } }
  check(actual_ids == expected_ids, "Pagination duplicated, skipped or reordered posts: #{actual_ids.inspect}")
  check(!pages.values.join.include?('>Future post<'), "Future post was rendered")
  check(!pages.values.join.include?('>Unpublished post<'), "Unpublished post was rendered")
end

baseline = build_home
check(first_page(baseline).map { |entry| entry[:type] } == ["list"] * 10, "Default homepage must remain a list")
check(first_page(baseline).none? { |entry| entry[:body].include?("<img") }, "List thumbnails must be disabled by default")
check_pagination(baseline, (1..23).to_a)

featured = build_home(home: { "feature_latest" => true, "card_count" => 3 }, preview: true)
lead, *rest = first_page(featured)
check(first_page(featured).map { |entry| entry[:type] } == ["home-feature"] + ["home-card"] * 3 + ["list"] * 6, "Wrong feature/card/list split")
check(lead[:body].include?('src="/preview/images/lead.svg"'), "Feature did not use header.image")
check(lead[:body].include?("FULL_EXCERPT_END"), "Feature excerpt was truncated")
check(lead[:body].include?('class="page__meta"'), "Feature metadata missing")
check(rest[0][:body].include?('src="/preview/images/teaser.svg"'), "Card did not prefer header.teaser")
check(rest[1][:body].include?('src="/preview/images/card.svg"'), "Card did not fall back to header.image")
check(!rest[2][:body].include?("<img"), "Imageless card rendered an image")
check(rest[0][:body].include?('class="page__meta"'), "Card metadata missing")
check(!rest[0][:body].include?("FULL_EXCERPT_END"), "Card excerpt should keep the usual length")
check(entries(featured.fetch("page2/index.html")).all? { |entry| entry[:type] == "list" }, "Later pages must use the normal list")
check(featured.fetch("index.html").include?('href="/preview/page2/"'), "Next-page link missing")
check_pagination(featured, (1..23).to_a)

four_cards = build_home(home: { "feature_latest" => true, "card_count" => 4 })
check(first_page(four_cards).map { |entry| entry[:type] } == ["home-feature"] + ["home-card"] * 4 + ["list"] * 5, "Four-card layout incorrect")

cards_only = build_home(home: { "feature_latest" => false, "card_count" => 3 }, teaser: "/images/fallback.svg")
check(first_page(cards_only).map { |entry| entry[:type] } == ["home-card"] * 3 + ["list"] * 7, "Cards must work independently")
check(first_page(cards_only)[0][:body].include?('src="/preview/images/lead.svg"'), "Card header.image fallback missing")

feature_only = build_home(home: { "feature_latest" => true, "card_count" => -3 }, count: 5)
check(first_page(feature_only).map { |entry| entry[:type] } == ["home-feature"] + ["list"] * 4, "Negative card count should behave as zero")

fallback = build_home(home: { "card_count" => 4 }, count: 4, teaser: "/images/fallback.svg")
check(first_page(fallback)[3][:body].include?('src="/preview/images/fallback.svg"'), "Site teaser fallback missing")

few_posts = build_home(home: { "feature_latest" => true, "card_count" => 4 }, count: 2)
check(first_page(few_posts).map { |entry| entry[:type] } == %w[home-feature home-card], "Short page should render only available posts")

imageless = build_home(home: { "feature_latest" => true, "card_count" => 3 }, count: 5, imageless_latest: true)
check(!first_page(imageless).first[:body].include?("<img"), "Feature should require header.image")

hidden = build_home(home: { "feature_latest" => true, "card_count" => 3 }, hidden: true)
check(first_page(hidden).first[:id] == 2, "Hidden latest post should not become featured")
check(first_page(hidden).map { |entry| entry[:id] } == (2..11).to_a, "Feature layout must preserve the paginator's visible posts")
check_pagination(hidden, (2..23).to_a)

unpaginated = build_home(home: { "feature_latest" => true, "card_count" => 3 }, paginate: nil)
check(first_page(unpaginated).size == 23, "Unpaginated homepage lost posts")
check_pagination(unpaginated, (1..23).to_a)

check(!baseline.fetch("index.html").include?('class="home__archive-link"'), "Unconfigured homepage archive link rendered")
limited = build_home(home: { "post_limit" => 10, "archive_link" => { "url" => "/archive/", "label" => "All posts & news" } },
                     paginate: nil, hidden: true, archives: true)
check(first_page(limited).map { |entry| entry[:id] } == (2..11).to_a, "Limit must count ten visible posts")
check(limited.fetch("index.html").include?('<a href="/preview/archive/">All posts &amp; news</a>'), "Archive URL or label incorrect")
check(limited.fetch("index.html").index('class="home__archive-link"') > limited.fetch("index.html").rindex('class="list__item"'), "Archive link must follow posts")
check(entries(limited.fetch("archive/index.html")).map { |entry| entry[:id] } == (2..23).to_a, "Homepage limit affected the archive")

limited_sections = build_home(home: { "post_limit" => 10, "feature_latest" => true, "card_count" => 3 },
                              paginate: nil, hidden: true)
check(first_page(limited_sections).map { |entry| entry[:type] } == ["home-feature"] + ["home-card"] * 3 + ["list"] * 6, "Limit must include feature and cards")
check(first_page(limited_sections).map { |entry| entry[:id] } == (2..11).to_a, "Limited sections skipped or repeated posts")

paginated_limit = build_home(home: { "post_limit" => 3, "feature_latest" => true, "card_count" => 3,
                                    "archive_link" => { "url" => "/archive/" } })
check(first_page(paginated_limit).size == 10, "Homepage limit affected paginator size")
check_pagination(paginated_limit, (1..23).to_a)
check(paginated_limit.fetch("page2/index.html").include?('<a href="/preview/archive/">View the full archive</a>'), "Archive link should work independently on paginated pages")

zero_limit = build_home(home: { "post_limit" => 0, "feature_latest" => true, "card_count" => 3 }, paginate: nil)
check(first_page(zero_limit).empty?, "Zero limit should show no posts")
check(!zero_limit.fetch("index.html").include?('class="home-cards"'), "Zero limit rendered empty cards")
short_limit = build_home(home: { "post_limit" => 10 }, paginate: nil, count: 3)
check(first_page(short_limit).map { |entry| entry[:id] } == [1, 2, 3], "Limit exceeded available posts")
external_archive = build_home(home: { "archive_link" => { "url" => "https://example.org/archive/?x=1&y=2" } }, paginate: nil, count: 0)
check(external_archive.fetch("index.html").include?('href="https://example.org/archive/?x=1&amp;y=2"'), "External archive URL changed")
blank_archive = build_home(home: { "archive_link" => { "url" => " ", "label" => "No destination" } }, count: 0)
check(!blank_archive.fetch("index.html").include?('class="home__archive-link"'), "Blank archive URL rendered a link")

grid = build_home(home: { "feature_latest" => true, "card_count" => 3 }, entries_layout: "grid")
check(first_page(grid).last[:type] == "grid", "Existing entries_layout must be respected")
check(entries(grid.fetch("page2/index.html")).all? { |entry| entry[:type] == "grid" }, "Later grid pages changed")

empty = build_home(home: { "feature_latest" => true, "card_count" => 3 }, count: 0)
check(first_page(empty).empty?, "Empty homepage rendered post entries")
check(!empty.fetch("index.html").include?('class="home-cards"'), "Empty card wrapper rendered")

def featured_excerpt(pages)
  first_page(pages).first.fetch(:body)[/itemprop="description">(.*?)<\/p>/m, 1]&.strip
end

# Imported HTML often has single newlines between paragraphs, making Jekyll's
# default excerpt include the entire article. No front matter workaround needed.
html_body = '<p><img src="/images/lead.svg" alt=""></p>' + "\n" +
            '<figure><img src="/images/lead.svg" alt=""><figcaption>IMAGE_CAPTION</figcaption></figure>' + "\n" +
            '<h2>INTRO_HEADING</h2><p class="intro">Opening <strong>paragraph</strong> with a <a href="#">link</a>.</p>' + "\n" +
            '<p>SECOND_PARAGRAPH ' + ("More article content. " * 100) + '</p>'
generated_html = build_home(home: { "feature_latest" => true }, count: 1, excerpt: nil, body: html_body, extension: "html")
check(featured_excerpt(generated_html) == "Opening paragraph with a link.", "HTML fallback should use the first text paragraph, without images, captions or headings")

generated_markdown = build_home(home: { "feature_latest" => true }, count: 1, excerpt: nil,
                                body: "Opening **Markdown** paragraph.\n\nSECOND_PARAGRAPH remains in the article.")
check(featured_excerpt(generated_markdown) == "Opening Markdown paragraph.", "Normal Jekyll excerpts should still work")

no_separator = build_home(home: { "feature_latest" => true }, count: 1, excerpt: nil,
                          body: html_body, extension: "html", excerpt_separator: "")
check(featured_excerpt(no_separator) == "Opening paragraph with a link.", "Fallback should work when Jekyll excerpt generation is disabled")

long_paragraph = build_home(home: { "feature_latest" => true }, count: 1, excerpt: nil,
                            body: ("word " * 150) + "ARTICLE_END")
check(featured_excerpt(long_paragraph).split.size == 75, "Synthesized excerpts should be capped at 75 words")
check(!featured_excerpt(long_paragraph).include?("ARTICLE_END"), "Long single-paragraph posts should not appear in full")

manual_text = ("Chosen summary " * 60) + "MANUAL_EXCERPT_END"
manual = build_home(home: { "feature_latest" => true }, count: 1, excerpt: manual_text, body: html_body, extension: "html")
check(featured_excerpt(manual) == manual_text, "Manual excerpts should take precedence and retain their full length")

blank_excerpt = build_home(home: { "feature_latest" => true }, count: 1, excerpt: "", body: html_body, extension: "html")
check(featured_excerpt(blank_excerpt) == "Opening paragraph with a link.", "Blank excerpts should use the fallback")

empty_body = build_home(home: { "feature_latest" => true }, count: 1, excerpt: nil, body: "")
check(featured_excerpt(empty_body).nil?, "Empty posts should not render an empty summary")

list_images = build_home(list_teasers: true, teaser: "/images/fallback.svg", archives: true, preview: "archives")
images = first_page(list_images)
check(images[0][:body].include?('src="/preview/images/lead.svg"'), "List thumbnail should fall back to header.image")
check(images[1][:body].include?('src="/preview/images/teaser.svg"'), "List thumbnail should prefer header.teaser")
check(images[2][:body].include?('src="/preview/images/card.svg"'), "List header.image fallback missing")
check(images[3][:body].include?('src="/preview/images/fallback.svg"'), "List site teaser fallback missing")
check(images.all? { |entry| entry[:body].include?('alt="" width="320" height="180" loading="lazy" decoding="async"') }, "List images must be decorative, lazily loaded and reserve their aspect ratio")
check(images.all? { |entry| entry[:body].include?('aria-hidden="true" tabindex="-1"') }, "Duplicate thumbnail links should not create extra keyboard stops")
%w[archive category tag direct].each do |name|
  archived = entries(list_images.fetch("#{name}/index.html"))
  check(!archived.empty? && archived.all? { |entry| entry[:body].include?('archive__item--teaser') }, "Thumbnails missing from #{name} list")
end
check_pagination(list_images, (1..23).to_a)

no_default = build_home(list_teasers: true, count: 5, preview: "no-default")
check(first_page(no_default)[3..].none? { |entry| entry[:body].include?("<img") || entry[:body].include?('archive__item--teaser') }, "Imageless entries must keep the old text layout")

disabled_images = build_home(list_teasers: false, teaser: "/images/fallback.svg", count: 5)
check(first_page(disabled_images).none? { |entry| entry[:body].include?("<img") }, "Explicitly disabling list thumbnails must hide all list images")

blank_default = build_home(list_teasers: true, teaser: "", count: 4)
check(!first_page(blank_default)[3][:body].include?("<img"), "Blank site defaults must not produce broken images")

external_default = build_home(list_teasers: true, teaser: "https://example.test/default.jpg?w=320&h=180", count: 4)
check(first_page(external_default)[3][:body].include?('src="https://example.test/default.jpg?w=320&amp;h=180"'), "External image URLs must stay absolute and be escaped")

mixed_images = build_home(home: { "feature_latest" => true, "card_count" => 3 }, list_teasers: true,
                          teaser: "/images/fallback.svg", preview: true)
check(first_page(mixed_images).map { |entry| entry[:type] } == ["home-feature"] + ["home-card"] * 3 + ["list"] * 6, "List thumbnails must preserve the homepage sections")
check(first_page(mixed_images).first[:body].include?('src="/preview/images/lead.svg"'), "List thumbnails must not change the featured image")
check(entries(mixed_images.fetch("page2/index.html")).all? { |entry| entry[:body].include?('archive__item--teaser') }, "Thumbnails should also render on later list pages")
check_pagination(mixed_images, (1..23).to_a)

grid_images = build_home(entries_layout: "grid", list_teasers: true, count: 5)
check(first_page(grid_images).none? { |entry| entry[:body].include?('archive__item--teaser') }, "List thumbnail styling must not affect grid entries")
check(!first_page(grid_images).first[:body].include?("<img"), "Existing grid image fallback rules must be preserved")

puts "PASS: homepage sections, automatic/manual excerpts, list thumbnails, image fallbacks, accessible markup, archive lists, pagination and existing layouts."
