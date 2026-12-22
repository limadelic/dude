require 'erb'
require 'fileutils'
require_relative 'cover'
require_relative 'layout'
require_relative 'source'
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
      locals = { css: theme('book.css'), js: theme('book.js'), main: main }
      ERB.new(theme('template.html.erb')).result_with_hash(locals)
    end

    def main
      <<~HTML
        <main id="book">
        #{Cover.new.front}
        #{Layout.new(units).html}
        #{Cover.new.back}
        </main>
      HTML
    end

    def units
      [Title.new(@edition).unit] + Source.new(@docs).units
    end

    def theme(name)
      File.read(File.join(@docs, 'theme', name), encoding: 'UTF-8')
    end
  end
end
