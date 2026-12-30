require 'delegate'
require_relative '../grammar/sentence_help'

module Dude
  module Interface
    module Help
      class BookShell < SimpleDelegator
        Grammar = Interface::Grammar
        include Grammar

        def print_table(list, **options)
          rest = list.reject { SentenceHelp.book?(_1) }
          __getobj__.print_table(SentenceHelp.book_rows, **options)
          __getobj__.say "\nMore:"
          __getobj__.print_table(rest, **options)
        end
      end
    end
  end
end
