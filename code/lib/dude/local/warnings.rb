require 'json'
require_relative 'resolver'

module Dude
  module Local
    class Warnings
      def initialize(input, claude)
        @resolver = Resolver.new(input, claude)
        @claude = claude
      end

      def call
        return [] unless home

        [fork_row, registry].flatten
      end

      private

      def path
        @resolver.path
      end

      def home
        @resolver.home
      end

      def fork_row
        owner = @resolver.parent
        return [] unless owner && @resolver.fork && missing_row?(owner)

        file = File.join(owner, Resolver::ROOT)
        ["local: no path row for #{@resolver.fork} #{file}:1"]
      end

      def missing_row?(owner)
        !@resolver.base.include?('.') && !@resolver.indexed_key(owner)
      end

      def registry
        file = File.join(@claude, 'locals.json')
        entry = registered(file)
        return [] if entry.nil? || File.expand_path(entry) == path

        ["local: locals.json differs #{file}:1"]
      end

      def registered(file)
        return unless File.file?(file)

        table = JSON.parse(File.read(file))
        table[@resolver.name] if table.is_a?(Hash)
      rescue JSON::ParserError, SystemCallError
        nil
      end
    end
  end
end
