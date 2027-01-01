require 'thor'
require 'json'
require_relative 'bar'
require_relative 'hooks'
require_relative '../terminal'
require_relative '../dudes/no_dude'
require_relative '../dudes/dom/list'
require_relative '../dudes/lists/list'
require_relative '../dudes/lists/known'
require_relative 'nobody'
require_relative 'registry'
require_relative 'grammar/sentence'
require_relative 'grammar/sentence_help'
require_relative 'commands/notes/recap_command'
require_relative 'commands/transcript_command'
require_relative 'help/command'
require_relative 'grammar/entry/sentence_entry'
require_relative '../env'
require_relative '../usage/disk/hdd'
require_relative '../start/commit/tcr'
require_relative 'commands/notes/global'
require_relative 'commands/rug'
require_relative 'commands/acts/migos_command'
require_relative '../minion/no_worktree'
require_relative '../start/yolo'
require_relative '../start/guide'
require_relative '../start/update'
require_relative 'commands/notes/print_local'
require_relative '../dudes/talk/home_file'
require_relative '../dudes/lists/twins'
require_relative 'pomo/command'
require_relative '../dudes/roster/listener'
require_relative '../local/section/heard'

module Dude
  module Interface
    Command = Help::Command
    class Cli < Command
      Heard = Local::Section::Heard
      HEARD = Heard::ALL
      Entry = Grammar::Entry
      Usage = Interface::Commands::Usage
      Notes = Dude::Interface::Commands::Notes
      TranscriptCommand = Interface::Commands::TranscriptCommand
      Rug = Interface::Commands::Rug
      MigosCommand = Interface::Commands::Acts::MigosCommand
      Hooks = Interface::Hooks
      Bar = Interface::Bar
      NoWorktree = Minion::NoWorktree
      extend Entry::SentenceEntry
      include Grammar
      extend SentenceHelp
      include Start::Commit
      include Dude::Usage::Disk
      include Notes
      include Start
      HomeFile = Dudes::Talk::HomeFile
      RecapCommand = Notes::RecapCommand
      TEXT = Usage::TEXT
      List = Dudes::Dom::List
      Twins = Dudes::Lists::Twins
      Known = Dudes::Lists::Known
      NoDude = Dudes::NoDude
      Loaded = Registry::LOADED
      PomoCommand = Pomo::Command
      Listener = Dudes::Roster::Listener

      def self.start(*)
        Listener.hear(**HEARD)
        super
      rescue NoDude
        refuse
      end

      def self.refuse
        nobody = Nobody.new(Known.new(Loaded))
        raise Refusal, nobody.text if nobody.none?

        raise
      end

      def self.exit_on_failure? = true

      map 'dom' => :doms

      desc "don", "Show the don of a dom"
      def don = Terminal.abort("Usage: dude don DOM")

      desc "doms", "List doms: emoji, name, row count"
      def doms
        Terminal.puts List.new.call
      end

      desc "migos", "Show your migos"
      def migos(*words) = MigosCommand.new(words, Loaded).call

      desc "home_file PATH", "Print a home file for the hook", hide: true
      def home_file(path) = HomeFile.new(path).call
      desc "pomo [PHASE]",
        "Start the timer: work, break, long break; -sound -msg"
      stop_on_unknown_option! :pomo
      def pomo(*words) = PomoCommand.new.run(words)

      desc "tcr FILES", "Test && commit || revert"
      def tcr(*files)
        result = Tcr.new(files).run
        Terminal.exit(result ? 0 : 1)
      end

      desc "yolo", "Agent view with no permission prompts"
      stop_on_unknown_option! :yolo
      def yolo(*args)
        Terminal.abort TEXT if args.any?
        Yolo.new.run
      end

      desc "guide", "Open the guide of the book"
      def guide(*args)
        Terminal.abort TEXT if args.any?
        Guide.new.run
      end

      desc "version", "Print the version of dude"
      def version = Terminal.puts(Gems.version)

      desc "update", "Update dude to the newest version"
      def update = Update.new.run

      desc "hdd", "Show the size of the dude and tmp folders"
      def hdd = Hdd.new.run

      desc "global [SECTION]", "Print the global CLAUDE.md or one section of it"
      def global(*words) = Global.new.run(words)

      desc "rug [SECTION|global [cp|SECTION]]", "Print the rug or one section"
      def rug(*words) = Rug.new.run(words)

      desc "local [SECTION]", "Print the local or one section"
      def local(*words) = PrintLocal.new.run(words)

      desc "set KEY [WORDS|off]", "Write a line of your local; off cuts it"
      def set(*) = Terminal.abort(TEXT)

      desc "bar [PIECE...] [on|off]", Bar.summary
      def bar(*words) = Bar.new.run(words)
      map 'status_line' => :bar

      desc "hooks [on|off]", "Put the dude hooks in or out of settings.json"
      def hooks(*words) = Hooks.new.run(words)

      desc "twins", "List the twins and the strays as JSON", hide: true
      def twins = Twins.new(Loaded).run

      desc "no_worktree", "Hook: an agent gets no worktree", hide: true
      def no_worktree = NoWorktree.new.run

      desc "transcript", "Manage transcripts", hide: true
      subcommand :transcript, TranscriptCommand

      register RecapCommand, 'recap', 'recap',
        'Before a compact, save what you typed in the local ' \
        '(dude hooks on runs it)'
    end
  end
end
