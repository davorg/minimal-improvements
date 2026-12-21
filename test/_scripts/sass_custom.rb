require "fileutils"
require "jekyll"
require "tmpdir"

def build_styles(skin: nil, custom: false, legacy: false, legacy_entry: false, legacy_skin: nil, override: false)
  Dir.mktmpdir("minimal-sass-custom-") do |directory|
    source = File.join(directory, "source")
    destination = File.join(directory, "site")
    FileUtils.mkdir_p(source)
    if legacy_entry
      FileUtils.mkdir_p(File.join(source, "assets", "css"))
      File.write(File.join(source, "assets", "css", "main.scss"), <<~SCSS)
        ---
        ---
        @import "minimal-mistakes/skins/{{ site.minimal_mistakes_skin | default: 'default' }}";
        @import "minimal-mistakes";
      SCSS
    end
    if override
      FileUtils.mkdir_p(File.join(source, "_sass", "minimal-mistakes"))
      FileUtils.cp(File.expand_path("../../_sass/minimal-mistakes.scss", __dir__), File.join(source, "_sass", "minimal-mistakes.scss"))
      File.write(File.join(source, "_sass", "minimal-mistakes", "_print.scss"),
                 ".legacy-site-override { color: #123456; }")
      FileUtils.mkdir_p(File.join(source, "_sass", "minimal-mistakes", "skins"))
      dark_skin = File.read(File.expand_path("../../_sass/minimal-mistakes/skins/_dark.scss", __dir__))
      File.write(File.join(source, "_sass", "minimal-mistakes", "skins", "_dark.scss"),
                 dark_skin + "\n.legacy-skin-override { color: #123456; }")
    end
    if custom
      FileUtils.mkdir_p(File.join(source, "_sass", "minimal-improvements"))
      File.write(File.join(source, "_sass", "minimal-improvements", "_custom.scss"), <<~SCSS)
        .site-extension {
          border-bottom: 1px solid $border-color;
          color: $muted-text-color;
        }
        .page__footer { outline: 3px solid #123456; }
      SCSS
    end
    settings = Jekyll.configuration(
      "config" => [], "source" => source, "destination" => destination,
      "theme" => "minimal-improvements-jekyll", "quiet" => true,
      "sass" => { "style" => "expanded" }
    )
    settings[legacy ? "minimal_mistakes_skin" : "minimal_improvements_skin"] = skin if skin
    settings["minimal_mistakes_skin"] = legacy_skin if legacy_skin
    Jekyll::Site.new(settings).process
    File.read(File.join(destination, "assets", "css", "main.css"))
  end
end

baseline = build_styles(skin: "default")
raise "Missing skin setting changed defaults" unless build_styles == baseline
raise "Missing theme styles" unless baseline.include?(".page__footer")
raise "Default hook emitted custom styles" if baseline.include?(".site-extension")

skins = Dir.glob(File.expand_path("../../_sass/minimal-mistakes/skins/_*.scss", __dir__))
skins.each do |path|
  skin = File.basename(path, ".scss").delete_prefix("_")
  css = build_styles(skin: skin, custom: true)
  raise "Legacy skin setting changed #{skin}" unless build_styles(skin: skin, custom: true, legacy: true) == css
  custom_rules = css[/\.site-extension\s*\{([^}]+)\}/, 1]
  raise "Site hook missing for #{skin}" unless custom_rules
  raise "Skin tokens unavailable for #{skin}" unless custom_rules.include?("border-bottom: 1px solid") &&
                                                          custom_rules.include?("color:") && !custom_rules.include?("$")
  footer_rules = css.scan(/\.page__footer\s*\{([^}]+)\}/).flatten
  raise "Hook must follow theme CSS for #{skin}" unless footer_rules.size >= 2 &&
                                                        footer_rules.last.include?("outline: 3px solid #123456")
end
raise "No skins checked" if skins.empty?

dark = build_styles(skin: "dark")
raise "Old stylesheet imports changed" unless build_styles(skin: "dark", legacy: true, legacy_entry: true) == dark
raise "New skin setting should take precedence" unless build_styles(skin: "dark", legacy_skin: "air") == dark
overridden = build_styles(skin: "dark", override: true)
raise "Legacy site partial override lost" unless overridden.include?(".legacy-site-override")
raise "Legacy skin override lost" unless overridden.include?(".legacy-skin-override")
raise "Existing overrides changed through new imports" unless build_styles(skin: "dark", override: true, legacy: true, legacy_entry: true) == overridden

puts "Site Sass extension checks passed for #{skins.size} skins."
