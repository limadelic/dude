require 'json'
require_relative 'document'
require_relative '../homes'
require_relative '../helpers'
require_relative '../local/block'
require_relative '../helpers/caller_local'
require_relative '../helpers/notes/recap_command'
require_relative '../grammar/section_name'

module Dude
  module Texts
    class LocalFile
      def run(words)
        text = words.empty? ? stdin : ''
        return Helpers::Notes::RecapCommand.recap(text) if hook?(text)

        print_local(words)
      end

      private

      def print_local(words)
        file = path(words)
        missing = "no local at #{Homes.tilde(file)}"
        unreadable = "cannot read #{Homes.tilde(file)}"
        Document.new(file, missing, unreadable).run(words)
      end

      def stdin
        return '' if $stdin.tty?
        return '' unless IO.select([$stdin], nil, nil, 1)

        $stdin.read
      end

      def hook?(text)
        data = JSON.parse(text)
        data.is_a?(Hash) && (data.key?('hook_event_name') || data.key?('cwd'))
      rescue StandardError
        false
      end

      def path(words)
        own = Helpers::CallerLocal.new(Helpers.registry)
        name = own.name || default_name(words)
        abort 'failed: no session' unless name
        file = own.name ? own.path : Local::Resolver.path_of(name)
        file || abort(Local::Block.missing(name))
      end

      def default_name(words)
        Grammar::SectionName.default unless words.empty?
      end
    end
  end
end
