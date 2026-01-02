# discourse_math_bundle

This repository packages MathJax and KaTeX assets into a Ruby gem for the Discourse math plugin. Vendored assets are copied from npm and published with the gem so downstream apps can rely on a fixed, tested bundle.

## Requirements
- Ruby >= 3.2
- pnpm >= 9

## Project layout
- `lib/`: gem entry point and version constants.
- `vendor/assets/`: vendored MathJax and KaTeX bundles (`mathjax/`, `katex/`).
- `Rakefile`: asset update, verification, and publish tasks.

## Updating assets
- Pin versions by editing `package.json` and `lib/discourse_math_bundle/version.rb`, then run:
  - `bundle exec rake assets:update`
- To update to the latest npm versions and refresh assets in one step:
  - `bundle exec rake assets:upgrade`
- To confirm the bundle is present before a release:
  - `bundle exec rake assets:verify`

## Building and releasing
- Build locally: `gem build discourse_math_bundle.gemspec`
- Publish: `bundle exec rake gem:publish` (requires RubyGems credentials and a clean working tree)

## Notes
- Do not edit files in `vendor/assets/` by hand; always regenerate via Rake tasks.
