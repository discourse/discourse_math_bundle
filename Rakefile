# frozen_string_literal: true

require "bundler/gem_tasks"
require "fileutils"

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

    puts "Assets updated successfully!"
    puts ""
    puts "MathJax files: #{Dir.glob(File.join(VENDOR_ASSETS, 'mathjax', '**', '*')).count { |f| File.file?(f) }} files"
    puts "KaTeX files: #{Dir.glob(File.join(VENDOR_ASSETS, 'katex', '**', '*')).count { |f| File.file?(f) }} files"
  end
end

namespace :gem do
  desc "Build and publish the gem to RubyGems"
  task :publish do
    # Verify clean git state
    unless system("git diff --quiet HEAD 2>/dev/null")
      warn("Warning: Working directory has uncommitted changes")
    end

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

def copy_mathjax
  mathjax_src = File.join(NODE_MODULES, "mathjax")
  mathjax_font_src = File.join(NODE_MODULES, "@mathjax", "mathjax-newcm-font")
  mathjax_dest = File.join(VENDOR_ASSETS, "mathjax")

  # Root JS files
  %w[core.js loader.js startup.js].each do |file|
    src = File.join(mathjax_src, file)
    if File.exist?(src)
      FileUtils.cp(src, mathjax_dest)
      puts "  Copied #{file}"
    end
  end

  # Output bundle files
  %w[
    tex-chtml.js tex-chtml-nofont.js
    tex-mml-chtml.js tex-mml-chtml-nofont.js
    tex-svg.js tex-svg-nofont.js
    tex-mml-svg.js tex-mml-svg-nofont.js
    mml-chtml.js mml-chtml-nofont.js
    mml-svg.js mml-svg-nofont.js
  ].each do |file|
    src = File.join(mathjax_src, file)
    if File.exist?(src)
      FileUtils.cp(src, mathjax_dest)
      puts "  Copied #{file}"
    end
  end

  # Directories to copy
  %w[input a11y sre output adaptors ui].each do |dir|
    src = File.join(mathjax_src, dir)
    if File.directory?(src)
      FileUtils.cp_r(src, File.join(mathjax_dest, dir))
      puts "  Copied #{dir}/"
    end
  end

  # Fonts from @mathjax/mathjax-newcm-font
  fonts_src = File.join(mathjax_font_src, "chtml", "woff2")
  fonts_dest = File.join(mathjax_dest, "woff-v2")
  FileUtils.mkdir_p(fonts_dest)

  if File.directory?(fonts_src)
    font_count = 0
    Dir.glob(File.join(fonts_src, "*.woff2")).each do |font|
      FileUtils.cp(font, fonts_dest)
      font_count += 1
    end
    puts "  Copied #{font_count} font files to woff-v2/"
  end
end

def copy_katex
  katex_src = File.join(NODE_MODULES, "katex", "dist")
  katex_dest = File.join(VENDOR_ASSETS, "katex")

  # Main files
  %w[katex.min.js katex.min.css].each do |file|
    src = File.join(katex_src, file)
    if File.exist?(src)
      FileUtils.cp(src, katex_dest)
      puts "  Copied #{file}"
    end
  end

  # Contrib directory (only needed files)
  contrib_dest = File.join(katex_dest, "contrib")
  FileUtils.mkdir_p(contrib_dest)

  %w[mhchem.min.js copy-tex.min.js].each do |file|
    src = File.join(katex_src, "contrib", file)
    if File.exist?(src)
      FileUtils.cp(src, contrib_dest)
      puts "  Copied contrib/#{file}"
    end
  end

  # Fonts directory (woff and woff2 only)
  fonts_dest = File.join(katex_dest, "fonts")
  FileUtils.mkdir_p(fonts_dest)

  font_count = 0
  Dir.glob(File.join(katex_src, "fonts", "*.{woff,woff2}")).each do |font|
    FileUtils.cp(font, fonts_dest)
    font_count += 1
  end
  puts "  Copied #{font_count} font files"
end

# Default task
task default: "assets:update"
