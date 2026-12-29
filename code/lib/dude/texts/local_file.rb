require_relative '../terminal'
require 'json'
require_relative 'document'
require_relative '../homes'
require_relative '../helpers/registry'
require_relative '../local/block'
require_relative '../helpers/caller_local'
require_relative '../helpers/notes/recap_command'
require_relative '../bar/input'

module Dude
  module Texts
    class LocalFile
      include Helpers
      include Local
      LOADED = Helpers::Registry::LOADED
      Input = Bar::Input
      RecapCommand = Helpers::Notes::RecapCommand
      NO_FOLDER = 'no local here or above, start one with: dude edit KEY WORDS'

      def initialize(input = Input.new)
        @input = input
      end

      def run(words)
        text = words.empty? ? @input.read : ''
        return RecapCommand.recap(text) if hook?(text)

        own.name ? print_own(words) : print_folder(words)
      end

      private

      def own = @own ||= CallerLocal.new(LOADED)

      def print_own(words)
        file = own.path || Terminal.abort(Block.missing(own.name))
        document(file).run(words)
      end

      def print_folder(words)
        file = own.path || Terminal.abort(NO_FOLDER)
        Terminal.puts Homes.tilde(file)
        document(file).run(words)
      end

      def document(file)
        missing = "no local at #{Homes.tilde(file)}"
        unreadable = "cannot read #{Homes.tilde(file)}"
        Document.new(file, missing, unreadable)
      end

      def hook?(text)
        data = JSON.parse(text)
        data.is_a?(Hash) && (data.key?('hook_event_name') || data.key?('cwd'))
      rescue StandardError
        false
      end
    end
  end
end
