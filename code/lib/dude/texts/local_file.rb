require_relative '../terminal'
require 'json'
require_relative 'document'
require_relative '../homes'
require_relative '../helpers/registry'
require_relative '../local/block'
require_relative '../helpers/caller_local'
require_relative '../helpers/notes/recap_command'
require_relative '../grammar/section_name'
require_relative '../bar/input'
require_relative '../local/resolver'

module Dude
  module Texts
    class LocalFile
      include Helpers
      include Grammar
      include Local
      LOADED = Helpers::Registry::LOADED

      Input = Bar::Input
      NO_SESSION = Block::NO_SESSION
      RecapCommand = Helpers::Notes::RecapCommand

      def initialize(input = Input.new)
        @input = input
      end

      def run(words)
        text = words.empty? ? @input.read : ''
        return RecapCommand.recap(text) if hook?(text)

        print_local(words)
      end

      private

      def print_local(words)
        file = path(words)
        missing = "no local at #{Homes.tilde(file)}"
        unreadable = "cannot read #{Homes.tilde(file)}"
        Document.new(file, missing, unreadable).run(words)
      end

      def hook?(text)
        data = JSON.parse(text)
        data.is_a?(Hash) && (data.key?('hook_event_name') || data.key?('cwd'))
      rescue StandardError
        false
      end

      def path(words)
        own = CallerLocal.new(LOADED)
        name = own.name || default_name(words)
        Terminal.abort NO_SESSION unless name
        file = own.name ? own.path : Resolver.path_of(name)
        file || Terminal.abort(Block.missing(name))
      end

      def default_name(words)
        SectionName.default unless words.empty?
      end
    end
  end
end
