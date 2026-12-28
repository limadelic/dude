require 'thor'
require 'json'
require_relative '../terminal'
require_relative '../dom/list'
require_relative '../dudes/lists/list'
require_relative '../grammar/sentence'
require_relative '../grammar/sentence_help'
require_relative 'notes/recap_command'
require_relative 'transcript_command'
require_relative 'command'
require_relative 'entry/sentence_entry'
require_relative '../bar'
require_relative '../hooks'
require_relative '../env'
require_relative '../disk/hdd'
require_relative '../texts/global'
require_relative '../launch/no_worktree'
require_relative '../texts/local_file'
require_relative '../dudes/talk/home_file'
require_relative '../dudes/lists/twins'
require_relative '../pomo/pomo'
require_relative '../pomo/command'

module Dude
  module Helpers
    def self.cli = Cli

    class Cli < Command
      extend Entry::SentenceEntry
      extend Grammar::SentenceHelp

      def self.exit_on_failure? = true

      map 'dom' => :doms

      desc "don", "Show the don of a dom"
      def don = Terminal.abort("Usage: dude don DOM")

      desc "doms", "List doms: emoji, name, row count"
      def doms
        Terminal.puts Dude::Dom::List.new.call
      end

      desc "home_file PATH", "Print a home file for the hook", hide: true
      def home_file(path) = Dude::Dudes::Talk::HomeFile.new(path).call
      desc "pomo [PHASE]",
        "Start the timer: work, break, long break; -sound -msg"
      stop_on_unknown_option! :pomo
      def pomo(*words) = Dude::Pomo::Command.new.run(words)

      desc "tcr FILES", "Test && commit || revert"
      def tcr(*files)
        require_relative '../commit/tcr'
        result = Dude::Commit::Tcr.new(files).run
        Terminal.exit(result ? 0 : 1)
      end

      desc "yolo", "Agent view with no permission prompts"
      stop_on_unknown_option! :yolo
      def yolo(*args)
        Terminal.abort Usage::TEXT if args.any?
        require_relative '../launch/yolo'
        Dude::Launch::Yolo.new.run
      end

      desc "guide", "Open the guide of the book"
      def guide(*args)
        Terminal.abort Usage::TEXT if args.any?
        require_relative '../launch/guide'
        Dude::Launch::Guide.new.run
      end

      desc "version", "Print the version of dude"
      def version = Terminal.puts(Env.version)

      desc "hdd", "Show the size of the dude and tmp folders"
      def hdd = Dude::Disk::Hdd.new.run

      desc "global [SECTION]", "Print the global CLAUDE.md or one section of it"
      def global(*words) = Dude::Texts::Global.new.run(words)

      desc "local [SECTION]", "Print the local or one section"
      def local(*words) = Dude::Texts::LocalFile.new.run(words)

      desc "edit KEY [WORDS|off]", "Write a line of your local; off cuts it"
      def edit(*) = Terminal.abort(Usage::TEXT)

      desc "bar [PIECE...] [on|off]",
        "Print the bar or pieces: brain, usage or models; " \
        "on and off switch it"
      def bar(*words) = Bar.new.run(words)
      map 'status_line' => :bar

      desc "hooks [on|off]", "Put the dude hooks in or out of settings.json"
      def hooks(*words) = Hooks.new.run(words)

      desc "twins", "List the twins and the strays as JSON", hide: true
      def twins = Dude::Dudes::Lists::Twins.new.run

      desc "no_worktree", "Hook: an agent gets no worktree", hide: true
      def no_worktree = Dude::Launch::NoWorktree.new.run

      desc "transcript", "Manage transcripts", hide: true
      subcommand :transcript, TranscriptCommand

      register Notes::RecapCommand, 'recap', 'recap',
        'Before a compact, save what you typed in the local ' \
        '(dude hooks on runs it)'
    end
  end
end
