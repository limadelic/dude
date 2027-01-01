require_relative '../sentence'
require_relative '../../help/book_shell'

module Dude
  module Interface
    module Grammar
      module Entry
        module HelpLists
          BookShell = Help::BookShell

          def help(shell, subcommand = false)
            super(BookShell.new(shell), subcommand)
            shell.say "Sentence: dude FILTERS [COMMAND]"
            shell.say "Sentence filters: #{Sentence.filter_words}"
            shell.say "Sentence commands: #{Sentence.verbs}"
          end
        end
      end
    end
  end
end
