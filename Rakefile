# frozen_string_literal: true

require "bundler/gem_tasks"
require "fileutils"
require "json"
require "open3"

# Verify assets before building the gem
Rake::Task["build"].enhance(["assets:verify"])

ROOT = File.expand_path(__dir__)
NODE_MODULES = File.join(ROOT, "node_modules")
VENDOR_ASSETS = File.join(ROOT, "vendor", "assets")

namespace :assets do
  desc "Fetch latest packages from npm and copy to vendor directory"
  task :update do
    # Step 1: Install packages via pnpm
    puts "Fetching packages with pnpm..."
    unless system("pnpm install")
      abort("pnpm install failed")
    end

    # Step 2: Clean existing vendor directories
    puts "Cleaning vendor directories..."
    FileUtils.rm_rf(File.join(VENDOR_ASSETS, "mathjax"))
    FileUtils.rm_rf(File.join(VENDOR_ASSETS, "katex"))
    FileUtils.mkdir_p(File.join(VENDOR_ASSETS, "mathjax"))
    FileUtils.mkdir_p(File.join(VENDOR_ASSETS, "katex"))

    # Step 3: Copy MathJax files
    puts "Copying MathJax files..."
    copy_mathjax

    # Step 4: Copy KaTeX files
    puts "Copying KaTeX files..."
    copy_katex

    counts = verify_assets!

    puts "Assets updated successfully!"
    puts ""
    puts "MathJax files: #{counts[:mathjax]} files"
    puts "KaTeX files: #{counts[:katex]} files"
  end

  desc "Update npm dependencies to latest versions and refresh assets"
  task :upgrade do
    puts "Looking up latest npm versions..."
    mathjax_version = latest_npm_version("mathjax")
    mathjax_font_version = latest_npm_version("@mathjax/mathjax-newcm-font")
    katex_version = latest_npm_version("katex")

    update_package_json(
      mathjax: mathjax_version,
      mathjax_font: mathjax_font_version,
      katex: katex_version
    )
    update_version_constants(mathjax_version, katex_version)

    puts "Updated package.json to MathJax #{mathjax_version}, KaTeX #{katex_version}, and NewCM font #{mathjax_font_version}."
    Rake::Task["assets:update"].invoke
  end

  desc "Verify vendored assets are present"
  task :verify do
    counts = verify_assets!
    puts "MathJax files: #{counts[:mathjax]} files"
    puts "KaTeX files: #{counts[:katex]} files"
  end
end

namespace :gem do
  desc "Build and publish the gem to RubyGems"
  task :publish do
    # Verify clean git state
    unless system("git diff --quiet HEAD 2>/dev/null")
      warn("Warning: Working directory has uncommitted changes")
    end

    verify_assets!

    # Get version
    require_relative "lib/discourse_math_bundle/version"
    version = DiscourseMathBundle::VERSION

    # Build the gem
    puts "Building gem version #{version}..."
    unless system("gem build discourse_math_bundle.gemspec")
      abort("gem build failed")
    end

    gem_file = "discourse_math_bundle-#{version}.gem"

    # Push to RubyGems
    puts "Publishing #{gem_file} to RubyGems..."
    unless system("gem push #{gem_file}")
      abort("gem push failed")
    end

    # Cleanup
    FileUtils.rm(gem_file)

    puts "Successfully published discourse_math_bundle #{version}"
  end
end

def verify_assets!
  mathjax_manifest = build_mathjax_manifest
  katex_manifest = build_katex_manifest

  missing_npm = []
  missing_vendor = []

  (mathjax_manifest + katex_manifest).each do |entry|
    missing_npm << entry[:src] unless File.exist?(entry[:src])
    missing_vendor << entry[:dest] unless File.exist?(entry[:dest])
  end

  if missing_npm.any?
    relative = missing_npm.map { |p| p.sub("#{ROOT}/", "") }.sort
    abort("Missing npm package files (run `pnpm install`): #{relative.join(', ')}")
  end

  if missing_vendor.any?
    relative = missing_vendor.map { |p| p.sub("#{ROOT}/", "") }.sort
    abort("Missing vendored assets (run `rake assets:update`): #{relative.join(', ')}")
  end

  mathjax_count = mathjax_manifest.count
  katex_count = katex_manifest.count

  { mathjax: mathjax_count, katex: katex_count }
end

def build_mathjax_manifest
  mathjax_src = File.join(NODE_MODULES, "mathjax")
  mathjax_font_src = File.join(NODE_MODULES, "@mathjax", "mathjax-newcm-font")
  mathjax_dest = File.join(VENDOR_ASSETS, "mathjax")

  manifest = []

  # Read mathjax package.json to get the files field
  pkg = JSON.parse(File.read(File.join(mathjax_src, "package.json")))
  files_patterns = pkg["files"] || []

  # Expand globs for root-level JS files
  files_patterns.each do |pattern|
    next unless pattern.end_with?(".js") || pattern == "*.js"

    Dir.glob(File.join(mathjax_src, pattern)).each do |src|
      next unless File.file?(src)
      basename = File.basename(src)
      # Skip node-specific files
      next if basename.start_with?("node-")
      manifest << { src: src, dest: File.join(mathjax_dest, basename) }
    end
  end

  # Copy directories listed in package.json files field
  files_patterns.each do |pattern|
    src_dir = File.join(mathjax_src, pattern)
    next unless File.directory?(src_dir)

    Dir.glob(File.join(src_dir, "**", "*")).each do |src|
      next unless File.file?(src)
      rel_path = src.sub("#{mathjax_src}/", "")
      manifest << { src: src, dest: File.join(mathjax_dest, rel_path) }
    end
  end

  # Dynamic font components for both HTML and SVG output.
  %w[chtml svg].each do |output|
    dynamic_src = File.join(mathjax_font_src, output, "dynamic")
    dynamic_dest = File.join(
      mathjax_dest, "fonts", "mathjax-newcm-font", output, "dynamic"
    )

    files = Dir.glob(File.join(dynamic_src, "*.js")).sort

    if files.empty?
      abort("Missing MathJax dynamic font components for #{output}")
    end

    files.each do |src|
      manifest << {
        src: src,
        dest: File.join(dynamic_dest, File.basename(src))
      }
    end
  end

  # Fonts from @mathjax/mathjax-newcm-font (chtml/woff2 -> woff-v2)
  fonts_src = File.join(mathjax_font_src, "chtml", "woff2")
  fonts_dest = File.join(mathjax_dest, "woff-v2")
  Dir.glob(File.join(fonts_src, "*.woff2")).each do |src|
    manifest << { src: src, dest: File.join(fonts_dest, File.basename(src)) }
  end

  manifest
end

def build_katex_manifest
  katex_src = File.join(NODE_MODULES, "katex")
  katex_dest = File.join(VENDOR_ASSETS, "katex")

  manifest = []

  # Read katex package.json
  pkg = JSON.parse(File.read(File.join(katex_src, "package.json")))
  files_patterns = pkg["files"] || []

  # We only care about dist/ contents
  return manifest unless files_patterns.include?("dist/")

  dist_src = File.join(katex_src, "dist")

  # Main minified files
  %w[katex.min.js katex.min.css].each do |file|
    manifest << { src: File.join(dist_src, file), dest: File.join(katex_dest, file) }
  end

  # Contrib minified files
  Dir.glob(File.join(dist_src, "contrib", "*.min.js")).each do |src|
    manifest << { src: src, dest: File.join(katex_dest, "contrib", File.basename(src)) }
  end

  # Font files (woff and woff2 only)
  Dir.glob(File.join(dist_src, "fonts", "*.{woff,woff2}")).each do |src|
    manifest << { src: src, dest: File.join(katex_dest, "fonts", File.basename(src)) }
  end

  manifest
end

def latest_npm_version(package)
  stdout, stderr, status = Open3.capture3("pnpm", "view", package, "version")
  unless status.success?
    message = stderr.strip
    message = stdout.strip if message.empty?
    abort("Failed to fetch latest version for #{package}: #{message}")
  end

  version = stdout.strip
  abort("No version returned for #{package}") if version.empty?
  version
end

def update_package_json(versions)
  package_json_path = File.join(ROOT, "package.json")
  data = JSON.parse(File.read(package_json_path))
  data["dependencies"] ||= {}
  data["dependencies"]["mathjax"] = versions.fetch(:mathjax)
  data["dependencies"]["@mathjax/mathjax-newcm-font"] = versions.fetch(:mathjax_font)
  data["dependencies"]["katex"] = versions.fetch(:katex)
  File.write(package_json_path, JSON.pretty_generate(data) + "\n")
end

def update_version_constants(mathjax_version, katex_version)
  version_path = File.join(ROOT, "lib", "discourse_math_bundle", "version.rb")
  contents = File.read(version_path)
  unless contents.match?(/MATHJAX_VERSION = "/) && contents.match?(/KATEX_VERSION = "/)
    abort("Expected MATHJAX_VERSION and KATEX_VERSION in #{version_path}")
  end

  updated = contents
    .gsub(/MATHJAX_VERSION = "[^"]+"/, "MATHJAX_VERSION = \"#{mathjax_version}\"")
    .gsub(/KATEX_VERSION = "[^"]+"/, "KATEX_VERSION = \"#{katex_version}\"")

  File.write(version_path, updated) if updated != contents
end

def copy_mathjax
  manifest = build_mathjax_manifest
  copy_from_manifest(manifest, "mathjax")
end

def copy_katex
  manifest = build_katex_manifest
  copy_from_manifest(manifest, "katex")
end

def copy_from_manifest(manifest, name)
  manifest.each do |entry|
    FileUtils.mkdir_p(File.dirname(entry[:dest]))
    FileUtils.cp(entry[:src], entry[:dest])
  end
  puts "  Copied #{manifest.count} #{name} files"
end

# Default task
task default: "assets:update"
