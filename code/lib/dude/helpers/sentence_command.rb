require_relative '../sentence'
require_relative '../dom/store'
require_relative '../dom/unknown'
require_relative '../silo/eli_check'
require_relative '../silo/list'
require_relative '../silo/report'
require_relative 'color_command'
require_relative 'doms_command'
require_relative 'list_command'
require_relative 'message_command'
require_relative 'move_command'
require_relative 'new_command'
require_relative 'retire_command'
require_relative 'selection'
require_relative 'sort_command'
require_relative 'switch_command'

module Dude
  module Helpers
    class SentenceCommand
      USAGE = 'Usage: dude FILTERS [COMMAND]'
      ACTIONS = {
        'list' => :list, 'off' => :off, 'rm' => :rm, '-rm' => :restore,
        'sort' => :sort, 'eli' => :eli, 'new' => :new, 'move' => :move,
        'color' => :color, 'on' => :on, 'message' => :message
      }

      def initialize(words, registry)
        @words = words
        @registry = registry
        @sentence = Dude::Sentence.new(words)
        @lists = ListCommand.new(words, registry)
      end

      def call
        return DomsCommand.new(@words, @registry).call if doms?

        send(ACTIONS.fetch(@sentence.command, :usage))
      rescue Dude::Dom::Unknown => e
        abort e.message
      end

      private

      def doms?
        @sentence.terms.any? { |term| term.kind == 'doms' }
      end

      def list
        return @lists.list if @lists.listed?
        return named if named?

        Selection.new(@words, @registry).call
      end

      def named
        return check(single.name) if single.kind == 'silo'

        dons(single.name)
      end

      def off
        return @lists.off if @lists.listed?
        return usage if @words[-2] == 'color'

        switch.off
      end

      def on = switch.on

      def switch
        return usage if @sentence.terms.empty?

        SwitchCommand.new(@words, @registry)
      end

      def rm
        return RetireCommand.new(@words, @registry).remove if retiring?
        return usage unless @lists.listed?

        return @lists.off if @sentence.words.empty?

        @lists.rm(@sentence.words.map(&:to_i))
      end

      def restore
        return usage if @sentence.terms.empty?

        RetireCommand.new(@words, @registry).restore
      end

      def retiring?
        !@lists.listed? && @sentence.words.empty? && @sentence.terms.any?
      end

      def new
        NewCommand.new(@words, @registry).call
      end

      def move
        return usage if @sentence.terms.empty?

        MoveCommand.new(@words, @registry).call
      end

      def color
        return usage if @sentence.terms.empty?

        ColorCommand.new(@words, @registry).call
      end

      def message
        MessageCommand.new(@words, @registry).call
      end

      def sort
        return usage if @sentence.terms.empty?

        SortCommand.new(@words, @registry).call
      end

      def eli
        blocks = Selection.new(@words, @registry).blocks
        check = Dude::Silo::EliCheck.new(blocks)
        puts check.lines
        exit 1 if check.failed?
      end

      def check(name)
        report = Dude::Silo::Report.new(name)
        puts report.call
        exit 1 unless report.ok?
      end

      def dons(dom)
        Dude::Dom::Store.new(@registry).verify!(dom)
        puts Dude::Silo::List.new.dons(dom)
      end

      def named?
        %w[silo don].include?(single&.kind)
      end

      def single
        terms = @sentence.terms
        terms.first if terms.one? && !terms.first.minus?
      end

      def usage
        warn USAGE
        exit 1
      end
    end
  end
end
