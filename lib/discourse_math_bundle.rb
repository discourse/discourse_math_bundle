# frozen_string_literal: true

require_relative "discourse_math_bundle/version"

module DiscourseMathBundle
  class << self
    def root
      @root ||= File.expand_path("..", __dir__)
    end

    def vendor_path
      @vendor_path ||= File.join(root, "vendor", "assets")
    end

    def mathjax_path
      @mathjax_path ||= File.join(vendor_path, "mathjax")
    end

    def katex_path
      @katex_path ||= File.join(vendor_path, "katex")
    end

    def mathjax_version
      MATHJAX_VERSION
    end

    def katex_version
      KATEX_VERSION
    end

    def paths
      {
        mathjax: {
          root: mathjax_path,
          core: File.join(mathjax_path, "core.js"),
          loader: File.join(mathjax_path, "loader.js"),
          startup: File.join(mathjax_path, "startup.js"),
          tex_chtml: File.join(mathjax_path, "tex-mml-chtml.js"),
          tex_svg: File.join(mathjax_path, "tex-mml-svg.js"),
          input: File.join(mathjax_path, "input"),
          a11y: File.join(mathjax_path, "a11y"),
          sre: File.join(mathjax_path, "sre"),
          fonts: File.join(mathjax_path, "woff-v2"),
        },
        katex: {
          root: katex_path,
          js: File.join(katex_path, "katex.min.js"),
          css: File.join(katex_path, "katex.min.css"),
          contrib: File.join(katex_path, "contrib"),
          fonts: File.join(katex_path, "fonts"),
        },
      }
    end
  end
end
