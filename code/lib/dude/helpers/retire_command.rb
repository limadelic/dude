require_relative '../silo/claude'
require_relative '../silo/roster'
require_relative '../silo/stop'
require_relative '../silo/wake'
require_relative 'selection'

module Dude
  module Helpers
    class RetireCommand
      def initialize(words, registry)
        @words = words
        @registry = registry
      end

      def remove
        run(@registry) do |name, id, _folder|
          Dude::Silo::Roster.new.remove('silos', name)
          Dude::Silo::Stop.new(id).call
          puts "removed: #{name}"
        end
      end

      def restore
        run(@registry.retired) do |name, id, folder|
          Dude::Silo::Roster.new.restore('silos', name)
          Dude::Silo::Wake.new(id, folder).call
          puts "back: #{name}"
        end
      end

      private

      def run(registry)
        results = pending(registry).map do |name, id, folder|
          attempt { yield name, id, folder }
        end
        exit 1 if results.include?(false)
      end

      def attempt
        yield
        true
      rescue Dude::Silo::Claude::Failed => e
        puts "failed: #{e.message}"
        false
      end

      def pending(registry)
        names = Selection.new(@words, registry).silo_names
        ordered(names.map { |name| [name, registry.roster[name]] })
          .map { |name, row| [name, row['id'], folder(registry, row)] }
      end

      def ordered(pairs)
        mine, others = pairs.partition do |_name, row|
          row['id'] == ENV['CLAUDE_CODE_SESSION_ID']
        end
        others + mine
      end

      def folder(registry, row)
        File.expand_path(registry.doms.dig(row['dom'], 'path'))
      end
    end
  end
end
