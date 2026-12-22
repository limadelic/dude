require 'thor'
require 'json'
require_relative '../dom/list'
require_relative '../silo/list'
require_relative '../sentence'
require_relative 'local_command'
require_relative 'dudes_command'
require_relative 'background_tasks_command'
require_relative 'transcript_command'
require_relative 'sentence_entry'

module Dude
  module Helpers
    class Cli < Thor
      extend SentenceEntry

      def self.exit_on_failure? = true

      map 'dom' => :doms

      desc "don", "Show the don of a dom"
      def don = abort("Usage: dude don DOM")

      desc "doms", "List doms: emoji, name, row count"
      def doms
        puts Dude::Dom::List.new.call
      end

      desc "status_line", "Render status line"
      def status_line
        require_relative '../status_line/runner'
        input = STDIN.read
        input = '{}' if input.strip.empty?
        Dude::StatusLine::Runner.new(input, dudes: Dude::Dudes::Dudes.new.all).run
      end

      desc "pomo", "Render pomo timer"
      def pomo
        require_relative '../pomo/pomo'
        puts Dude::Pomo::Pomo.new.to_s
      end

      desc "pub [NAME]", "Register as a pub dude"
      def pub(name = nil)
        require_relative '../dudes/dudes'
        require_relative '../dudes/pub'
        result = Dude::Dudes::Pub.new(target: Dir.pwd).pub(Dir.pwd, name)
        puts result
      end

      desc "sub [NAME]", "Register as a sub dude (private to nearest pub)"
      def sub(name = nil)
        require_relative '../dudes/dudes'
        dude = dudes.current
        raise "No dude running" unless dude

        puts dude.sub(name)
      end

      desc "unpub", "Tear down all pub dudes"
      def unpub
        require_relative '../dudes/dudes'
        dude = dudes.current
        raise "No dude running" unless dude

        dude.unpub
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
      def abide
        require 'json'
        puts current_dude.abide
      end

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
        require_relative '../dudes/tcr'
        result = Dude::Dudes::Tcr.new(files).run
        exit(result ? 0 : 1)
      end

      desc "news [OPTIONS]", "Report on latest Claude Code releases"
      option :limit, type: :numeric, default: 5,
        desc: "Number of releases to show"
      def news
        require_relative '../news/news'
        Dude::News::News.new(limit: options[:limit]).run
      end

      desc "alley-pr", "Create PR for current branch"
      def alley_pr
        require_relative '../dudes/alley_pr'
        puts Dude::Dudes::AlleyPr.new.execute
      rescue StandardError => e
        puts e.message
      end

      desc "dudes", "Manage dudes"
      subcommand :dudes, DudesCommand

      desc "background_tasks", "Manage background tasks"
      subcommand :background_tasks, BackgroundTasksCommand

      desc "transcript", "Manage transcripts"
      subcommand :transcript, TranscriptCommand

      private

      def current_dude
        require_relative '../dudes/dudes'
        dudes.current or raise "No dude running"
      end

      def dudes
        @dudes ||= Dude::Dudes::Dudes.new
      end
    end

    Cli.register LocalCommand, 'local', 'local', 'Local file of this session'

    REGISTRY = Dude::Transcript::SiloRegistry.new.tap(&:load)

    def self.registry = REGISTRY
  end
end
