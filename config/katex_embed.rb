# Copyright 2016-2024 The Khronos Group Inc.
#
# SPDX-License-Identifier: Apache-2.0

#require 'asciidoctor/extensions' unless RUBY_ENGINE == 'opal'
RUBY_ENGINE == 'opal' ? (require 'katex_embed/extension') : (require_relative 'katex_embed/extension')

# All the inline macros we need
Asciidoctor::Extensions.register do
    postprocessor LinkOrEmbedKatex
end
