require 'erb'
require 'fileutils'
require_relative 'contents'
require_relative 'cover'
require_relative 'drawer'
require_relative 'glossary'
require_relative 'index'
require_relative 'links'
require_relative 'layout'
require_relative 'map'
require_relative 'name'
require_relative 'source'
require_relative 'switch'
require_relative 'title'

module Book
  class Build
    def initialize(docs:, output:, edition:)
      @docs = docs
      @output = output
      @edition = edition
    end

    def call
      FileUtils.mkdir_p(File.dirname(@output))
      File.write(@output, page)
      @output
    end

    private

    def page
      locals = { title: name.title, css: css, js: js, main: main }
      ERB.new(theme('template.html.erb')).result_with_hash(locals)
    end

    def css
      theme('book.css') + cover_css + face_css +
        theme('drawer.css') + matrix_css
    end

    def js
      theme('book.js') + theme('drawer.js') + theme('theme.js')
    end

    def cover_css
      data = "data:image/webp;base64,#{picture}"
      theme('cover.css').gsub('cover.webp', data)
    end

    def face_css
      face = portrait('cover_face.webp')
      face ? theme('face.css').gsub('cover_face.webp', face) : ''
    end

    def picture
      [File.binread(File.join(@docs, 'theme', 'cover.webp'))].pack('m0')
    end

    def portrait(file)
      path = File.join(@docs, 'theme', file)
      return unless File.exist?(path)

      "data:image/webp;base64,#{[File.binread(path)].pack('m0')}"
    end

    def portraits
      [portrait('author_classic.webp'), portrait('author_matrix.webp')]
    end

    def matrix_css
      theme('matrix.css').gsub('url(cover_matrix.webp)', matrix_picture)
    end

    def matrix_picture
      data = portrait('cover_matrix.webp')
      data ? "url(#{data})" : 'none'
    end

    def name
      Name.new(File.read(File.join(@docs, 'title.md'), encoding: 'UTF-8'))
    end

    def main
      numbers = Layout.new(units({})).numbers
      list = units(numbers)
      <<~HTML
        <main id="book">
        #{Cover.new(name, *portraits).front}
        #{Layout.new(list).html}
        #{Cover.new(name).back}
        </main>
        #{Switch.new.html}
        #{drawer(list, numbers)}
      HTML
    end

    def drawer(list, numbers)
      Drawer.new(list, numbers).html
    end

    def units(numbers)
      preface, *parts = Source.new(@docs, numbers).units
      reference = reference_units(parts, numbers)
      [
        Title.new(name, @edition).unit, preface,
        Contents.new(parts + reference, numbers).unit,
        *parts, *reference
      ]
    end

    def reference_units(parts, numbers)
      [
        Map.new(parts).unit, glossary.unit,
        Index.new(parts, glossary.terms, numbers).unit
      ]
    end

    def glossary
      @glossary ||= Glossary.new(
        File.join(@docs, 'glossary.md'), Links.new(Source.new(@docs).names)
      )
    end

    def theme(name)
      File.read(File.join(@docs, 'theme', name), encoding: 'UTF-8')
    end
  end
end
