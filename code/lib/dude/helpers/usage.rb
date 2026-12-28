require_relative '../terminal'
require_relative '../grammar/everybody'
require_relative '../refusal'

module Dude
  def self.usage = Helpers.usage

  module Helpers
    def self.usage = Usage

    module Usage
      def self.text = TEXT

      TEXT = 'Usage: dude FILTERS [COMMAND]'

      def usage
        Terminal.warn TEXT
        Terminal.exit 1
      end

      def needs_name(verb)
        raise Refusal, "#{verb} needs a name"
      end

      def needs_one(terms)
        return unless Grammar.everybody(terms).call

        raise Refusal, 'that means more than one dude: name one'
      end
    end
  end
end
