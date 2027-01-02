require_relative '../../../env'
require_relative 'document'
require_relative '../usage'
require_relative '../../../local/path'
require_relative '../../../files'
require_relative '../../../terminal'
require_relative '../../../local/section/no_number'
require_relative '../../../local/section/append'
require_relative '../../../local/section/regions'
require_relative '../../../local/recap/lock'
require_relative '../../../local/text'

module Dude
  module Interface
    module Commands
      module Notes
        class Global
          include Usage
          Path = Local::Path
          NoNumber = Local::Section::NoNumber
          Append = Local::Section::Append
          Regions = Local::Section::Regions
          Lock = Local::Recap::Lock
          Text = Local::Text
          FILE = 'CLAUDE.md'
          MISSING = 'no global yet, write your rules in ~/.claude/CLAUDE.md'
          UNREADABLE = 'cannot read the global CLAUDE.md'

          def initialize(path = File.join(Env.claude, FILE))
            @path = path
          end

          def run(words)
            return add(words) if adds?(words)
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

          def adds?(words) = words.drop(1).include?('add')

          def add(words)
            section, text = split(words, 'add')
            Terminal.abort no_words(section) if text.empty?
            locked { Text.write(@path, appended(section, text)) }
            Terminal.puts Env.tilde(@path)
          end

          def locked(&) = Lock.new(Lock.key(@path)).call(&)

          def appended(section, text)
            row = "- #{text.join(' ')}\n"
            edit = Append.new(lines, Regions.new(eli))
            edit.call(section.join(' '), row).join
          end

          def lines
            Terminal.abort MISSING unless file.present?
            file.text.dup.force_encoding('UTF-8').lines
          rescue SystemCallError
            Terminal.abort UNREADABLE
          end

          def eli = File.join(File.dirname(@path), '.eli.yml')

          def no_words(section)
            command = ['global', *section, 'add WORDS'].join(' ')
            "add takes the words, try: dude #{command}"
          end

          def cut(words)
            section, digits = split(words, 'rm')
            Terminal.abort no_number(section) if digits.empty?
            Terminal.abort TEXT unless section.any? && numbers?(digits)
            locked { Text.write(@path, cut_text(section, digits)) }
            Terminal.puts Env.tilde(@path)
          end

          def cut_text(section, digits)
            document.cut(section, digits.map(&:to_i))
          end

          def no_number(section) = NoNumber.text(['global', *section].join(' '))

          def numbers?(words) = words.all? { |word| word.match?(/\A\d+\z/) }

          def split(words, word)
            at = words.index(word)
            [words.take(at), words.drop(at + 1)]
          end
        end
      end
    end
  end
end
