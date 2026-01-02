# AGENTS.md

This file provides guidance to AI Agents when working with code in this repository.

## Overview

This gem packages MathJax and KaTeX assets for the Discourse math plugin. Assets are copied from npm packages into `vendor/assets/` and published with the gem.

## Project Structure
- `lib/` holds the Ruby gem entry point (`lib/discourse_math_bundle.rb`) and version constants (`lib/discourse_math_bundle/version.rb`).
- `vendor/assets/` contains generated MathJax and KaTeX bundles copied from npm packages (`vendor/assets/mathjax/`, `vendor/assets/katex/`).
- `Rakefile` defines asset update and gem publish tasks.
- `package.json` declares the npm dependencies used to fetch assets; `node_modules/` is generated.

## Commands
- `bundle install`: install Ruby development dependencies.
- `pnpm install`: fetch MathJax/KaTeX packages into `node_modules/`.
- `bundle exec rake assets:update` (or `rake`): installs npm deps, refreshes `vendor/assets/` from `node_modules/`.
- `bundle exec rake assets:upgrade`: update to latest npm versions and refresh assets.
- `bundle exec rake assets:verify`: verify vendored assets are present.
- `gem build discourse_math_bundle.gemspec`: build the gem locally.
- `bundle exec rake gem:publish`: build and push the gem to RubyGems.

## Architecture

**Version management**: Three version constants in `lib/discourse_math_bundle/version.rb` (`VERSION`, `MATHJAX_VERSION`, `KATEX_VERSION`) must stay synchronized with `package.json` dependencies. The `assets:upgrade` task handles this automatically.

**Asset pipeline**: `Rakefile` copies specific files from `node_modules/mathjax/`, `node_modules/@mathjax/mathjax-newcm-font/`, and `node_modules/katex/dist/` into `vendor/assets/`. The gem only includes files matching patterns in the gemspec.

**Consumer API**: The `DiscourseMathBundle` module exposes path helpers (`mathjax_path`, `katex_path`, `paths`) for downstream apps to locate vendored assets.

## Coding Style
- Ruby 2-space indentation with `# frozen_string_literal: true` headers.
- Never edit files in `vendor/assets/` by hand; always regenerate via `rake assets:update`.
- No automated tests; verify by running rake tasks and inspecting `vendor/assets/`.
