require 'thor'
require 'json'
require_relative '../dom/list'
require_relative '../dudes/list'
require_relative '../sentence'
require_relative '../sentence_help'
require_relative 'recap_command'
require_relative 'minion_command'
require_relative 'dudes_command'
require_relative 'background_tasks_command'
require_relative 'transcript_command'
require_relative 'help'
require_relative 'sentence_entry'
require_relative 'current_dude'
require_relative '../helpers'
require_relative '../bar'
require_relative '../hooks'
require_relative '../bin'
require_relative '../global'
require_relative '../no_worktree'
require_relative '../local_file'
require_relative '../dudes/home_file'
require_relative '../dudes/twins'
require_relative '../pomo/pomo'
require_relative '../pomo/command'

module Dude
  module Helpers
    class Cli < Thor
      extend SentenceEntry
      extend SentenceHelp
      extend Help
      include CurrentDude

      def self.exit_on_failure? = true

      map 'dom' => :doms

      desc "don", "Show the don of a dom"
      def don = abort("Usage: dude don DOM")

      desc "doms", "List doms: emoji, name, row count"
      def doms
        puts Dude::Dom::List.new.call
      end

      desc "home_file PATH", "Print a home file for the hook", hide: true
      def home_file(path) = Dude::Dudes::HomeFile.new(path).call
      desc "pomo [on]", "Show the pomo timer; on starts it"
      def pomo(word = nil) = Dude::Pomo::Command.new.run(word)

      desc "pub [NAME]", "Register as a pub dude"
      def pub(name = nil)
        require_relative '../pubs/dudes'
        require_relative '../pubs/pub'
        puts Dude::Pubs::Pub.new(target: Dir.pwd).pub(Dir.pwd, name)
      end

      desc "sub [NAME]", "Register as a sub dude (private to nearest pub)"
      def sub(name = nil) = puts(current_dude.sub(name))

      desc "unpub", "Tear down all pub dudes"
      def unpub
        current_dude.unpub
        puts "clean"
      end

      desc "tell NAME MESSAGE", "Tell a dude something"
      def tell(name, *words)
        current_dude.tell(name, words.join(' '))
        puts "tell → #{name}"
      end

      desc "ask NAME MESSAGE", "Ask a dude something"
      def ask(name, *words)
        current_dude.ask(name, words.join(' '))
        puts "ask → #{name}"
      end

      desc "abide", "Watch inbox and return first message"
      def abide = puts(current_dude.abide)

      desc "abided [FROM] [REPLY]", "Dequeue wip, optionally reply"
      def abided(from = nil, reply = nil)
        current_dude.abided(from: from, reply: reply)
      end

      desc "reply TO MESSAGE", "Reply to a dude"
      def reply(to, *words)
        current_dude.reply(to: to, msg: words.join(' '))
      end

      desc "tcr FILES", "Test && commit || revert"
      def tcr(*files)
        require_relative '../pubs/tcr'
        result = Dude::Pubs::Tcr.new(files).run
        exit(result ? 0 : 1)
      end

      desc "news [LIMIT]", "Report on latest Claude Code releases"
      def news(*words)
        abort Usage::TEXT unless CommandShapes.numbers?(words)
        require_relative '../news/news'
        Dude::News::News.new(limit: (words.first || 5).to_i).run
      end

      desc "yolo", "Agent view with no permission prompts"
      stop_on_unknown_option! :yolo
      def yolo(*args)
        abort Usage::TEXT if args.any?
        require_relative '../yolo'
        Dude::Yolo.new.run
      end

      desc "version", "Print the version of dude"
      def version = puts(Dude::Bin.version)

      desc "global [SECTION]", "Print the global CLAUDE.md or one section of it"
      def global(*words) = Dude::Global.new.run(words)

      desc "local [SECTION]",
        "Print the local of this session or one section of it"
      def local(*words) = Dude::LocalFile.new.run(words)

      desc "bar [PIECE|on|off|sort]", "Print the bar or a piece, switch it"
      def bar(*words) = Dude::Bar.new.run(words)
      map 'status_line' => :bar

      desc "hooks [on|off]", "Put the dude hooks in or out of settings.json"
      def hooks(*words) = Dude::Hooks.new.run(words)

      desc "twins", "List the twins and the strays as JSON"
      def twins = Dude::Dudes::Twins.new.run

      desc "no_worktree", "Hook: an agent gets no worktree", hide: true
      def no_worktree = Dude::NoWorktree.new.run

      desc "alley-pr", "Create PR for current branch"
      def alley_pr
        require_relative '../pubs/alley_pr'
        puts Dude::Pubs::AlleyPr.new.execute
      rescue StandardError => e
        puts e.message
      end

      desc "dudes", "Manage dudes"
      subcommand :dudes, DudesCommand

      desc "background_tasks", "Manage background tasks"
      subcommand :background_tasks, BackgroundTasksCommand

      desc "transcript", "Manage transcripts"
      subcommand :transcript, TranscriptCommand

      register RecapCommand, 'recap', 'recap', 'Give a session its local'
      register MinionCommand, 'minion', 'minion [NAME]', MinionCommand::HELP
    end
  end
end
