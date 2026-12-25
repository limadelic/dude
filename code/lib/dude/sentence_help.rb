module Dude
  module SentenceHelp
    LINES = {
      'ls' => ['ls [FILTERS]', 'List the dudes under their doms'],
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
      'eli' => ['eli [global|pr|local]', 'Lint the rules of the dudes'],
      'rm' => ['NAME rm', 'Take a dude out'],
      '-rm' => ['NAME -rm', 'Bring back a dude that rm took out'],
      'color' => ['[NAME] color [COLOR]', 'Show or set the color of a dude'],
      'mv' => ['NAME mv NEW_NAME', 'Give a dude a new name or a new dom'],
      'new' => ['new [NAME]', 'Make a dude, a fork or a dom'],
      'role' => ['FILTERS role', 'Print the role line of idols and cores'],
      'gig' => ['FILTERS gig', 'Print the gig line of solos'],
      'cat' => ['cat [SECTION]', 'Print your local, or each CLAUDE.md'],
      'riley' => ['[NAME] riley', 'Print the riley of a dude'],
      'todo' => ['[NAME] todo', 'Print the todos of a dude'],
      'todos' => ['[NAME] todos', 'Print the todos of a dude'],
      'rules' => ['[NAME] rules', 'Print the rules of a dude'],
      'plans' => ['[NAME] plans', 'Print the plans of a dude']
    }

    def start(args = ARGV, config = {})
      text = Dude::SentenceHelp.text(args)
      text ? puts(text) : super
    end

    def self.text(args)
      args = ['help', args.first] if args.size == 2 && args.last == '--help'
      verb, *words = args
      return unless verb == 'help' && words.any?

      lines = words.map { line(_1) }
      lines.join("\n") unless lines.include?(nil)
    end

    def self.line(word)
      usage, text = entry(word)
      "dude #{usage}  # #{text}" if usage
    end

    def self.entry(word)
      return LINES[word] if LINES.key?(word)

      name = Dude::Helpers::Cli.map.fetch(word, word).to_s.tr('-', '_')
      command = Dude::Helpers::Cli.all_commands[name]
      [command.usage, command.description] if command
    end
  end
end
