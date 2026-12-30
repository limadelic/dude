require_relative '../../../env'
require_relative 'document'
require_relative '../usage'
require_relative '../../../local/path'
require_relative '../../../files'
require_relative '../../../terminal'
require_relative '../../../local/section/no_number'

module Dude
  module Interface
    module Commands
      module Notes
        class Global
          include Usage
          Path = Local::Path
          NoNumber = Local::Section::NoNumber
          FILE = 'CLAUDE.md'
          MISSING = 'no global yet, write your rules in ~/.claude/CLAUDE.md'
          UNREADABLE = 'cannot read the global CLAUDE.md'

          def initialize(path = File.join(Env.claude, FILE))
            @path = path
          end

          def run(words)
            return document.run(words) unless words.include?('rm')

            cut(words)
          end

          def section?(words, whole: false)
            Document.new(file, '', '').found?(words, whole:)
          end

          def take(words) = Document.new(file, '', '').take(words)

          private

          def file = Path.new(@path)

          def document = Document.new(file, MISSING, UNREADABLE, numbered: true)

          def cut(words)
            section, digits = split(words)
            Terminal.abort no_number(section) if digits.empty?
            Terminal.abort TEXT unless section.any? && numbers?(digits)
            Files.write(@path, document.cut(section, digits.map(&:to_i)))
            Terminal.puts Env.tilde(@path)
          end

          def no_number(section) = NoNumber.text(['global', *section].join(' '))

          def numbers?(words) = words.all? { |word| word.match?(/\A\d+\z/) }

          def split(words)
            at = words.index('rm')
            [words.take(at), words.drop(at + 1)]
          end
        end
      end
    end
  end
end
