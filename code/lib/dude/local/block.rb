require_relative '../silo/eli'
require_relative 'index'
require_relative 'resolver'
require_relative 'ruling'
require_relative 'text'

module Dude
  module Local
    class Block
      KEY = /\A- (#{Ruling::KEY}):/
      PARENT = "Your parent's local is not yours."

      def initialize(input, claude)
        @resolver = Resolver.new(input, claude)
      end

      def call(fix: false)
        return unless @resolver.root

        [line(fix), forks].compact.join("\n")
      end

      def path
        @resolver.path
      end

      def own_text
        return unless path
        return if path == File.join(@resolver.root, Resolver::ROOT)

        Text.read(path) if File.file?(path)
      end

      def keys
        return unless path && File.file?(path)

        names = Index.new(Text.read(path)).rulings.lines
          .filter_map { |text| text[KEY, 1] }
        names = names.reject { |name| name.casecmp?('riley') }.uniq
        "keys: #{names.join(', ')}" if names.any?
      end

      private

      def line(fix)
        return missing unless path && (File.exist?(path) || silo_file?)
        return with_fix if fix && owned?

        [sentence, rules, lint].compact.join("\n")
      end

      def with_fix = [sentence, fix_order, lint, rules].compact.join("\n")

      def fix_order
        "Fix your local now. Keep the meaning of each ruling that still " \
          "holds; cut one that is done or replaced by a newer one. #{finish}"
      end

      def finish
        "Then run `eli #{path}` until it passes. " \
          'Say nothing to the human about it.'
      end

      def owned?
        @resolver.owned_path && hits.any?
      end

      def rules = Silo::Eli.rules.chomp

      def hits
        return [] unless File.file?(path)

        eli.hits
      end

      def eli = @eli ||= Silo::Eli.new(path)

      def sentence
        head = "Your local: #{path}#{state}"
        return "#{head}." unless @resolver.fork

        "#{head} (fork of #{@resolver.base}). #{PARENT}"
      end

      def lint
        return unless File.file?(path)

        result = eli.call.chomp
        result unless result == Silo::Eli::OK
      end

      def state
        ' (missing, create it)' unless File.exist?(path)
      end

      def silo_file?
        @resolver.silo_dir &&
          path == File.join(@resolver.silo_dir, Resolver::ROOT)
      end

      def missing
        return if @resolver.name.empty?

        "No local for #{@resolver.name}: ask silo to add your row."
      end

      def forks
        return if @resolver.fork

        rows = own_index.select { |key, _| key.start_with?(prefix) }
        return if rows.empty?

        links = rows.map { |key, entry| link(key, entry) }
        "Your forks' locals: #{links.join(', ')}"
      end

      def link(key, entry)
        target = File.expand_path(entry.strip, File.dirname(path))
        "#{key.delete_prefix(prefix)}: #{target}"
      end

      def prefix
        "#{@resolver.name} ⑂ "
      end

      def own_index
        return {} unless path && File.file?(path)

        Index.new(Text.read(path)).locals
      end
    end
  end
end
