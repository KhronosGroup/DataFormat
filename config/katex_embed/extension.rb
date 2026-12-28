# Copyright 2016-2024 The Khronos Group Inc.
#
# SPDX-License-Identifier: Apache-2.0

require 'asciidoctor/extensions' unless RUBY_ENGINE == 'opal'
require 'base64'

include ::Asciidoctor

class LinkOrEmbedKatex < Extensions::Postprocessor

  MathJaXScript = /<script type="text\/x-mathjax-config">((?!<\/script>).)+<\/script>/m
  MathJaXCDN = /<script src="https:\/\/cdnjs.cloudflare.com\/ajax\/libs\/mathjax\/[0-9].[0-9].[0-9]\/MathJax.js\?config=[-_A-Za-z]+"><\/script>/m

  MEDIA_TYPES = {
      '.woff' => 'font/woff',
      '.woff2' => 'font/woff2',
      '.ttf' => 'font/ttf'
  }.freeze

  REGEX = /(?<=url\()[^.]+.(woff|woff2|ttf)(?=\))|(?<=href=")[^.]+.(woff|woff2|ttf)(?=")/

  def process document, output

    # Conversion of math to KaTeX is now done at spec generation time.
    # Load KaTeX stylesheet and set up pre-loads of the math fonts or
    # embed same in the output document. Remove MathJaX script links.

    if document.attr? 'stem'
      katexpath = document.attr 'katexpath'
      katex = document.attr 'katex'

    katexScript = '
<!-- dragged in by font-awesome css included by asciidoctor, but preloaded in this extension for convenience -->
<link rel="preload" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/4.7.0/fonts/fontawesome-webfont.woff2?v=4.7.0" as="font" type="font/woff2" crossorigin="">'

      if katex == 'link'
        katexScript += '
<!-- Note: Chrome needs crossorigin="" even for same-origin fonts -->
<link rel="preload" href="<fontdir>/KaTeX_Main-Bold.woff2" as="font" type="font/woff2" crossorigin="">
<link rel="preload" href="<fontdir>/KaTeX_Main-Italic.woff2" as="font" type="font/woff2" crossorigin="">
<link rel="preload" href="<fontdir>/KaTeX_Main-Regular.woff2" as="font" type="font/woff2" crossorigin="">
<link rel="preload" href="<fontdir>/KaTeX_Math-Italic.woff2" as="font" type="font/woff2" crossorigin="">
<link rel="preload" href="<fontdir>/KaTeX_Size1-Regular.woff2" as="font" type="font/woff2" crossorigin="">
<link rel="preload" href="<fontdir>/KaTeX_Size2-Regular.woff2" as="font" type="font/woff2" crossorigin="">
<link rel="preload" href="<fontdir>/KaTeX_Size3-Regular.woff2" as="font" type="font/woff2" crossorigin="">
<link rel="preload" href="<fontdir>/KaTeX_Size4-Regular.woff2" as="font" type="font/woff2" crossorigin="">
<link rel="preload" href="<fontdir>/KaTeX_Typewriter-Regular.woff2" as="font" type="font/woff2" crossorigin="">'
        katexScript.gsub!('<fontdir>', katexpath + '/fonts')
        katexScript += "\n" + '<link rel="stylesheet" href="' + katexpath + '/katex.min.css">'
      elsif katex == 'embed'
        katexScript += "\n<style>\n"
        katexScript += File.read(katexpath + '/katex.min.css')
        katexScript += "\n</style>\n"

        katexScript = katexScript.gsub(REGEX) do |filename|
          file = File.binread(katexpath + '/' + filename)
          media_type = MEDIA_TYPES[File.extname(filename)]
          "data:#{media_type};base64,#{Base64.strict_encode64(file)}"
        end
      end

      output.sub! MathJaXScript, ''
      output.sub! MathJaXCDN, ''
      output.sub! /(?=<\/head>)/, katexScript
    end
    output
  end
end
