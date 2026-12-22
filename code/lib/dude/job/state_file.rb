require 'json'

module Dude
  module Job
    class StateFile
      def initialize(path, backup: true)
        @path = path
        @backup = backup
      end

      def merge(changes)
        rewrite { |json| json.merge(changes) }
      end

      def remove(key)
        rewrite { |json| json.reject { |name, _| name == key } }
      end

      private

      def rewrite
        text = File.read(@path)
        json = JSON.parse(text)
        updated = yield(json)
        store(text, updated) unless updated == json
      end

      def store(text, json)
        File.write("#{@path}.bak", text) if @backup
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
