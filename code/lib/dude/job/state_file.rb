require 'json'

module Dude
  module Job
    class StateFile
      def initialize(path)
        @path = path
      end

      def merge(changes)
        text = File.read(@path)
        updated = JSON.parse(text).merge(changes)
        store(text, updated) unless updated == JSON.parse(text)
      end

      private

      def store(text, json)
        File.write("#{@path}.bak", text)
        File.write(@path, dump(text, json))
      end

      def dump(text, json)
        pretty = text.chomp.include?("\n")
        body = pretty ? JSON.pretty_generate(json) : JSON.generate(json)
        text.end_with?("\n") ? "#{body}\n" : body
      end
    end
  end
end
