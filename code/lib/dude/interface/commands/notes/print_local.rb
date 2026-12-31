require_relative '../../../terminal'
require 'json'
require_relative 'document'
require_relative '../../../local/path'
require_relative '../../../env'
require_relative '../../registry'
require_relative '../../../local/block'
require_relative '../../../local/caller_local'
require_relative 'recap_command'

module Dude
  module Interface
    module Commands
      module Notes
        class PrintLocal
          include Local
          CallerLocal = Local::CallerLocal
          Path = Local::Path
          LOADED = Registry::LOADED
          NO_FOLDER = Block::NO_FOLDER

          def initialize(input = Terminal)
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
            Terminal.puts Env.tilde(file)
            document(file).run(words)
          end

          def document(file)
            missing = "no local at #{Env.tilde(file)}"
            unreadable = "cannot read #{Env.tilde(file)}"
            Document.new(Path.new(file), missing, unreadable)
          end

          def hook?(text)
            data = JSON.parse(text)
            data.is_a?(Hash) &&
              (data.key?('hook_event_name') || data.key?('cwd'))
          rescue StandardError
            false
          end
        end
      end
    end
  end
end
