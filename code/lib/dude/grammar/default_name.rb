require_relative '../env'
require_relative '../filters'
require_relative 'name'
require_relative 'sentence'
require_relative '../dudes/paint'

module Dude
  module Grammar
    def self.default_name = DefaultName
    def self.target(...) = DefaultName.target(...)

    module DefaultName
      def self.target = TARGET

      ANYWHERE = %w[on -rm]
      TARGET = [Filters::NAMED, Name::DEFAULT].freeze

      def self.words(sentence, words)
        return words unless names?(sentence)

        [*words, *TARGET]
      end

      def self.names?(sentence)
        return false if sentence.terms.any?
        return sentence.words.empty? if ANYWHERE.include?(sentence.command)

        shell? && shell_names?(sentence)
      end

      def self.shell_names?(sentence)
        case sentence.command
        when 'color' then sentence.words.any?
        when 'mv' then sentence.words.size == 1
        when 'off', 'rm' then sentence.words.empty?
        end
      end

      def self.new_default?(sentence)
        return false unless sentence.command == 'new'
        return false if sentence.terms.any?

        args = sentence.words
        args.empty? || color_pick?(args)
      end

      def self.color_pick?(args)
        args.size == 2 && args.first == 'color' &&
          Dudes::Paint::COLOR.match?(args[1])
      end

      def self.shell? = Env.session.nil?
    end
  end
end
