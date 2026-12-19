require 'thor'
require 'json'
require_relative '../dom/sort'
require_relative '../dom/fork'
require_relative '../dom/list'
require_relative '../silo/list'
require_relative '../loops/list'
require_relative '../loops/remove'
require_relative '../nags/list'
require_relative '../nags/remove'
require_relative '../silo/report'
require_relative '../local/line'
require_relative '../local/guard'
require_relative '../local/check'
require_relative 'type_commands'
require_relative 'selection'
require_relative 'don_command'

module Dude
  module Helpers
    class DudesCommand < Thor
      desc "list", "List all dudes"
      def list
        require 'json'
        require_relative '../dudes/dudes'
        puts JSON.generate(dudes.all.map(&:to_h))
      end

      private

      def dudes
        @dudes ||= Dude::Dudes::Dudes.new
      end
    end

    class BackgroundTasksCommand < Thor
      desc "list", "List all background tasks"
      def list
        require_relative '../dudes/background_tasks_cli'
        Dude::Dudes::BackgroundTasksCli.new.list
      end

      desc "kill PID", "Kill a background task"
      def kill(pid)
        require_relative '../dudes/background_tasks_cli'
        Dude::Dudes::BackgroundTasksCli.new.kill(pid)
      end
    end

    class TranscriptCommand < Thor
      desc "scan", "Scan transcripts and update usage cache"
      def scan
        run_scan_with_cleanup
      end

      private

      def run_scan_with_cleanup
        safe_perform_scan
      ensure
        remove_lock_file
      end

      def safe_perform_scan
        load_transcript_dependencies
        perform_scan
      rescue StandardError => e
        handle_scan_error(e)
      end

      def load_transcript_dependencies
        require_relative '../transcript/usage_cache_store'
        require_relative '../transcript/usage_scanner'
        require_relative '../status_line/price_table'
      end

      def perform_scan
        cache = load_cache
        scan_and_save(cache)
      end

      def load_cache
        cache_store = Dude::Transcript::UsageCacheStore.new
        cache_store.load(Dude::StatusLine::PriceTable.new)
      end

      def scan_and_save(cache)
        scanner = Dude::Transcript::UsageScanner.new
        paths = Dir.glob(File.expand_path('~/.claude/**/*.jsonl'))
        scanner.scan(cache, paths, ['5h', '7d'])
        Dude::Transcript::UsageCacheStore.new.save(cache)
        puts "scan complete"
      end

      def handle_scan_error(error)
        puts "scan error: #{error.message}"
      end

      def remove_lock_file
        lock_path = File.expand_path('~/.claude/dude/usage_cache.json.lock')
        File.delete(lock_path) if File.exist?(lock_path)
      end
    end

    class DomCommand < Thor
      desc "dom NAME [ACTION] [ARG]", "Run an action on a dom"
      def dom(name, *words)
        return Dude::Dom::Sort.new(name).call if words.first == "sort"
        return Dude::Dom::Fork.new(name, words[1]).call if words.first == "fork"

        Dude::Helpers::Selection.new('dom', ['dom', name, *words], Dude::Helpers.registry).call
      rescue Dude::Dom::Unknown => e
        abort e.message
      end
    end

    class LoopsCommand < Thor
      default_task :list

      desc "list [FILTERS]", "List cron loops"
      def list(*words)
        return puts(Dude::Loops::List.new.call) if words.empty?

        Dude::Helpers::Selection.new('loops', ['loops', *words], Dude::Helpers.registry).call
      end

      desc "rm N [N ...]", "Remove cron loops by row number"
      def rm(*numbers)
        clear(Dude::Loops::List.new.rows, numbers.map(&:to_i))
      end

      desc "off", "Remove every listed cron loop"
      def off
        rows = Dude::Loops::List.new.rows
        clear(rows, (1..rows.size).to_a)
      end

      private

      def clear(rows, numbers)
        Dude::Loops::Remove.new(rows).call(numbers)
      rescue Dude::Loops::Remove::Error => e
        warn e.message
        exit 1
      end
    end

    class NagsCommand < Thor
      default_task :list

      desc "list [FILTERS]", "List blocked jobs"
      def list(*words)
        return puts(Dude::Nags::List.new.call) if words.empty?

        Dude::Helpers::Selection.new('nags', ['nags', *words], Dude::Helpers.registry).call
      end

      desc "rm N [N ...]", "Clear blocked jobs by row number"
      def rm(*numbers)
        clear(Dude::Nags::List.new.rows, numbers.map(&:to_i))
      end

      desc "off", "Clear every listed blocked job"
      def off
        rows = Dude::Nags::List.new.rows
        clear(rows, (1..rows.size).to_a)
      end

      private

      def clear(rows, numbers)
        Dude::Nags::Remove.new(rows).call(numbers).each { |line| puts line }
      rescue Dude::Nags::Remove::Error => e
        warn e.message
        exit 1
      end
    end

    class LocalCommand < Thor
      default_task :line

      desc "line", "Print the local file of this session"
      def line
        data = input
        text = Dude::Local::Line.new(data, claude_home).call if data
        puts text unless text.to_s.empty?
      rescue StandardError
        nil
      end

      desc "guard", "Block writes to another session's local"
      def guard
        refusal = guarded_refusal
        return unless refusal

        warn refusal
        exit 2
      end

      desc "check [NAME]", "Block a stop when the local fails eli"
      def check(*words)
        reason = checked_reason(words.join(' '))
        puts JSON.generate(decision: 'block', reason: reason) if reason
      rescue StandardError
        nil
      end

      private

      def checked_reason(name)
        data = input
        data && Dude::Local::Check.new(data, claude_home, name).reason
      end

      def guarded_refusal
        data = input
        data && Dude::Local::Guard.new(data, claude_home).refusal
      rescue StandardError
        nil
      end

      def input
        data = JSON.parse(STDIN.read)
        data if data.is_a?(Hash) && home?(data['cwd'])
      rescue JSON::ParserError
        nil
      end

      def home?(cwd)
        cwd.is_a?(String) && File.directory?(cwd)
      end

      def claude_home
        "#{Dir.home}/.claude"
      end
    end

    class SiloCommand
      def run(words)
        name = silo_name(words)
        return usage if name.empty?

        check(name)
      end

      private

      def silo_name(words)
        words = words.drop(1) if words.first == 'check'
        words.join(' ')
      end

      def usage
        warn 'Usage: dude silo NAME'
        exit 1
      end

      def check(name)
        report = Dude::Silo::Report.new(name)
        puts report.call
        exit 1 unless report.ok?
      end
    end

    class Cli < Thor
      def self.exit_on_failure? = true

      desc "dom [NAME] [ACTION] [ARG]", "Run an action on a dom"
      def dom(*args) = args.empty? ? doms : DomCommand.new.dom(*args)

      desc "doms", "List doms: emoji, name, row count"
      def doms
        puts Dude::Dom::List.new.call
      end

      desc "silo NAME", "Check a silo: state, local and index"
      def silo(*words) = SiloCommand.new.run(words)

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

    class DonsCommand < Thor
      default_task :list

      desc "list", "List the don of each dom"
      def list
        puts Dude::Silo::List.new.dons
      end
    end

    class SilosCommand < Thor
      default_task :list

      desc "list", "List silos by dom, forks under their silo"
      def list(*words)
        Dude::Helpers::Selection.new('silos', ['silos', *words], Dude::Helpers.registry).call
      end
    end

    Cli.register SilosCommand, 'silos', 'silos', 'List silos by dom'
    Cli.register DonsCommand, 'dons', 'dons', 'List the don of each dom'
    Cli.register DonCommand, 'don', 'don', 'Show the don of a dom'
    Cli.register LoopsCommand, 'loops', 'loops', 'List cron loops'
    Cli.register NagsCommand, 'nags', 'nags', 'List blocked jobs'
    Cli.register LocalCommand, 'local', 'local', 'Local file of this session'

    REGISTRY = Dude::Transcript::SiloRegistry.new.tap(&:load)

    def self.registry = REGISTRY

    TypeCommands.new(REGISTRY).define_on(Cli)
  end
end
