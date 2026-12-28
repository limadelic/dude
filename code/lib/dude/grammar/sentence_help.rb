require_relative '../local/body'

module Dude
  module Grammar
    module SentenceHelp
      LINES = {
        'ls' => ['ls', 'List your dudes'],
        'dom' => ['dom NAME [COMMAND]', 'List the dudes of a dom'],
        'dons' => ['dons', 'List each dom with its don'],
        'cores' => ['cores [COMMAND]', 'List the core dudes'],
        'solos' => ['solos [COMMAND]', 'List the solo dudes'],
        'idols' => ['idols [COMMAND]', 'List the idol dudes'],
        'forks' => ['forks [COMMAND]', 'List the forks'],
        'core' => ['core NAME [COMMAND]', 'Show the core with that name'],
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
        'rm' => ['[NAME] rm', 'Stop a dude and strike it through in dude ls'],
        '-rm' => ['[NAME] -rm', 'Bring a removed dude back'],
        'color' => ['[NAME] color [COLOR]', 'Show or set the color of a dude'],
        'mv' => ['NAME mv NEW', 'Give a dude a new name'],
        'timeout' => [
          '[NAME] timeout [MINUTES]', 'Show or set the time limit of a minion'
        ],
        'new' => [
          'new [NAME] [color COLOR]', 'Make a dude in this folder and start him'
        ],
        'role' => ['FILTERS role', 'Print the role line of idols and cores'],
        'gig' => ['FILTERS gig', 'Print the gig line of solos'],
        'cat' => ['cat [SECTION]', 'Print your local, or each CLAUDE.md'],
        'minion' => ['minion [NAME]', 'Hook: a dude sends the minion'],
        'todo' => ['[NAME] todo', 'Print the todos of a dude'],
        'todos' => ['[NAME] todos', 'Print the todos of a dude'],
        'plan' => ['[NAME] plan ID', 'Print a plan of a dude']
      }

      BOOK = %w[
        yolo new ls on off mv rm bar global local eli hooks recap
      ]

      def start(args = ARGV, config = {})
        text = Dude::Grammar::SentenceHelp.text(args)
        text ? puts(text) : super
      end

      def self.text(args)
        verb, *words = args
        return unless verb == 'help' && words.any?

        lines = words.map { line(_1) }
        lines.join("\n") unless lines.include?(nil)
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

      def self.section?(word) = Local::Body.words.include?(word)

      def self.section(word) = ["[NAME] #{word}", "Print the #{word} of a dude"]

      def self.entry(word)
        return LINES[word] if LINES.key?(word)
        return section(word) if section?(word)

        name = Dude::Helpers::Cli.map.fetch(word, word).to_s.tr('-', '_')
        command = Dude::Helpers::Cli.all_commands[name]
        [command.usage, command.description] if command
      end
    end
  end
end
