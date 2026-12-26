require_relative '../commands'
require_relative '../helpers/cli'
require_relative '../local/body'
require_relative 'read_names'

module Dude
  module Guide
    class ReadShapes
      FILTERS = %w[doms dons cores solos idols forks]
      SECTIONS = Dude::Local::Body::HEADINGS.keys
      PIECES = %w[context brain models account pomo usage]
      READ = %w[version ls cat role gig global bar doms]
      WORDS = {
        filter: FILTERS, command: READ, piece: PIECES, section: SECTIONS
      }
      SHAPES = [
        *%w[help version ls cat role gig global bar doms eli nags loops local]
          .map { [_1] },
        ['eli', 'global'], ['eli', 'local'],
        ['help', :command], ['ls', :filter], ['global', :word],
        ['local', :section], ['local', :name],
        ['bar', :piece],
        *%w[role gig].map { [:name, _1] }
      ]

      def self.cli_words
        [*Helpers::Cli.all_commands.keys, *Helpers::Cli.map.keys]
          .flat_map { [_1, _1.tr('_', '-'), _1.tr('-', '_')] }
      end

      def self.reserved
        [
          *Dude::Commands::COMMANDS.words, *cli_words,
          *SHAPES.flatten.grep(String), *FILTERS, *PIECES, *SECTIONS
        ].uniq
      end

      def initialize(names = ReadNames.new)
        @names = names
      end

      def allow?(words)
        return false if words.any? { _1.start_with?('-') }

        SHAPES.any? { fits?(_1, words) }
      end

      private

      def fits?(shape, words)
        shape.size == words.size &&
          shape.zip(words).all? { |slot, word| slot?(slot, word) }
      end

      def slot?(slot, word)
        return slot == word if slot.is_a?(String)
        return name?(word) if slot == :name
        return true if slot == :word

        WORDS.fetch(slot).include?(word)
      end

      def name?(word)
        bare = word.delete_prefix('@')
        !self.class.reserved.include?(bare) && @names.dude?(bare)
      end
    end
  end
end
