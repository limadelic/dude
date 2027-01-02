require_relative '../../local/body'
require_relative '../../terminal'
require_relative '../commands/usage'
require_relative '../bar'
require_relative '../help/forms'

module Dude
  module Interface
    module Grammar
      module SentenceHelp
        Body = Local::Body
        Forms = Help::Forms

        LINES = {
          'all' => ['all [COMMAND]', 'Each dude on the list'],
          'ls' => ['ls', 'List your dudes'],
          'dom' => ['dom NAME [COMMAND]', 'List the dudes of a dom'],
          'dons' => ['dons', 'List each dom with its don'],
          'solos' => ['solos [COMMAND]', 'List the solo dudes'],
          'idols' => ['idols [COMMAND]', 'List the idol dudes'],
          'forks' => ['forks [COMMAND]', 'List the forks'],
          'solo' => ['solo NAME [COMMAND]', 'Show the solo with that name'],
          'idol' => ['idol NAME [COMMAND]', 'Show the idol with that name'],
          'fork' => ['fork NAME [COMMAND]', 'Show the forks with that name'],
          'nags' => ['nags [MESSAGE]', 'List the dudes that wait for you'],
          'loops' => ['loops', 'List the dudes with a loop'],
          'on' => ['[NAME] on', 'Bring a dude back with his session'],
          'off' => ['[NAME] off', 'Stop a dude and keep his session'],
          'sort' => ['dom NAME sort', 'Sort the dudes of a dom, the don first'],
          'eli' => [
            'eli [global|local]', 'Check a rules file for faults, by line'
          ],
          'rm' => ['[NAME] rm', 'Move a dude to /tmp'],
          '-rm' => ['[NAME] -rm', 'Bring a removed dude back'],
          'color' => [
            '[NAME] color [COLOR]', 'Show or set the color of a dude'
          ],
          'mv' => ['NAME mv NEW', 'Give a dude a new name'],
          'message' => ['NAME TEXT', 'Send words to a dude'],
          'timeout' => [
            '[NAME] timeout [MINUTES]', 'Show or set the time limit of a minion'
          ],
          'new' => [
            'new [NAME] [color COLOR]',
            'Make a dude in this folder and start him'
          ],
          'role' => ['FILTERS role', 'Print the role line of idols and dons'],
          'gig' => ['FILTERS gig', 'Print the gig line of solos'],
          'cat' => ['cat [SECTION]', 'Print your local, or each CLAUDE.md'],
          'migos' => ['migos', 'Show your migos'],
          'minion' => ['minion [NAME]', 'Hook: a dude sends the minion'],
          'todo' => ['[NAME] todo', 'Print the todos of a dude'],
          'todos' => ['[NAME] todos', 'Print the todos of a dude'],
          'plan' => ['[NAME] plan ID', 'Print a plan of a dude']
        }

        BOOK = %w[
          yolo new ls on off mv rm message bar global rug local eli hooks recap
        ]

        def start(args = Terminal.args, config = {})
          text = SentenceHelp.text(args)
          text ? Terminal.puts(text) : super
        end

        def self.text(args)
          verb, *words = args
          return unless verb == 'help' && words.any?

          lines = words.map { block(_1) }
          lines.flatten.join("\n") unless lines.include?(nil)
        end

        def self.block(word)
          usage, text = entry(word)
          Forms.lines(word, usage, text) if usage
        end

        def self.line(word)
          usage, text = entry(word)
          "dude #{usage}  # #{text}" if usage
        end

        def self.book?(row) = BOOK.include?(row.first.split[1])

        def self.book_rows
          BOOK.map do |word|
            usage, text = entry(word)
            ["dude #{usage}", "# #{text}"]
          end
        end

        def self.section?(word) = Body.words.include?(word)

        def self.section(word)
          ["[NAME] #{word}", "Print the #{word} of a dude"]
        end

        def self.entry(word)
          return LINES[word] if LINES.key?(word)
          return section(word) if section?(word)

          name = Cli.map.fetch(word, word).to_s.tr('-', '_')
          command = Cli.all_commands[name]
          [command.usage, command.description] if command
        end
      end
    end
  end
end
