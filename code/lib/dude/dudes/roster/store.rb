require 'json'
require_relative 'shape'
require_relative '../../files'

module Dude
  module Dudes
    class Roster
      class Store
        def initialize(path)
          @path = path
        end

        def read
          text = Files.found(@path, encoding: Encoding::UTF_8)
          return { 'doms' => {}, 'dudes' => {} } unless text

          Shape.new(JSON.parse(text)).call
        end

        def save(data)
          Files.mkdir_p(File.dirname(@path))
          Files.replace(@path, JSON.pretty_generate(data))
        end

        def discard = Files.mv(@path, Files.mktmpdir)
      end
    end
  end
end
