require_relative 'guide/judge'
require_relative 'guide/opener'
require_relative 'guide/pages'
require_relative 'guide/server'
require_relative 'guide/source'

module Dude
  module Guide
    PAGE = File.expand_path('guide/page', __dir__)

    def self.call(pages: Pages.new(PAGE), opener: Opener.new,
      source: Source.new(Judge.new))
      book = fetch(pages, source)
      server = Server.new(pages, -> { book })
      start(server, opener)
    rescue SignalException
      server&.stop
    end

    def self.fetch(pages, source)
      abort 'the guide has no pages: pack it first' unless pages.packed?
      book = source.call
      abort book[:line] unless book[:book]
      puts book[:line] if book[:line]
      book
    end

    def self.start(server, opener)
      puts "The guide is open at #{server.url}", 'Press Ctrl-C to close it.'
      $stdout.flush
      opener.call(server.url)
      server.call
    end
  end
end
