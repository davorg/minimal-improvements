require "json"

package_json = JSON.parse(File.read("package.json"))

Gem::Specification.new do |spec|
  spec.name                    = "minimal-improvements-jekyll"
  spec.version                 = package_json["version"]
  spec.authors                 = ["Dave Cross", "Michael Rose", "iBug"]

  spec.summary                 = %q{A flexible Jekyll theme derived from Minimal Mistakes.}
  spec.homepage                = "https://github.com/davorg/minimal-improvements"
  spec.license                 = "MIT"

  spec.metadata["plugin_type"] = "theme"

  spec.files                   = `git ls-files -z`.split("\x0").select do |f|
    f.match(%r{^(assets|_(data|includes|layouts|sass)/|(LICENSE|README|CHANGELOG)((\.(txt|md|markdown)|$)))}i)
  end

  spec.add_runtime_dependency "jekyll", ">= 3.7", "< 5.0"
  # Liquid 4 requires this, but Ruby 3.4+ no longer bundles it by default.
  spec.add_runtime_dependency "bigdecimal", ">= 1.3", "< 5"
  spec.add_runtime_dependency "jekyll-paginate", "~> 1.1"
  spec.add_runtime_dependency "jekyll-sitemap", "~> 1.3"
  spec.add_runtime_dependency "jekyll-gist", "~> 1.5"
  spec.add_runtime_dependency "jekyll-feed", "~> 0.1"
  spec.add_runtime_dependency "jekyll-include-cache", "~> 0.1"

  spec.add_development_dependency "bundler"
  spec.add_development_dependency "rake", ">= 12.3.3"
end
