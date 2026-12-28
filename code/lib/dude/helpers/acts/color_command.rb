require_relative '../../terminal'
require_relative '../../grammar/default_name'
require_relative '../../grammar/name'
require_relative '../../grammar/sentence'
require_relative '../../dudes/paint'
require_relative '../../local/block'
require_relative '../../dudes/lists/session_colors'
require_relative '../power/attempt'
require_relative '../selection'
require_relative '../target/targets'
require_relative '../usage'

module Dude
  module Helpers
    module Acts
      class ColorCommand
        include Usage

        SHAPES = [[Dude::Dudes::Paint::COLOR], []]

        def initialize(words, registry)
          @words = words
          @registry = registry
          @sentence = Dude::Grammar::Sentence.new(words)
          @color = @sentence.words.first
        end

        def call
          return show_dude if default?
          return own if @sentence.terms.empty?
          return usage unless @color

          paint_dudes
        end

        private

        def default? = outside? && @sentence.terms.empty? && @color.nil?

        def outside? = ENV['CLAUDE_CODE_SESSION_ID'].nil?

        def show_dude
          dude = default_dude
          Terminal.abort no_dude unless dude
          job = Dude::Dudes::Paint.job_of(dude.id)
          Terminal.abort Power::Attempt.line(dude.name) unless job

          show(job, dude.id)
        end

        def default_dude
          Target::Targets.new(
            Dude::Grammar::DefaultName::TARGET, @registry, takeover: false
          ).call.first
        end

        def no_dude = "no dude named #{Dude::Grammar::Name::DEFAULT}"

        def paint_dudes
          needs_one(@sentence.terms) unless unpainted?
          dudes = Target::Targets.new(@words, @registry).call
          failed = dudes.reject { |dude| paint(dude) }
          Selection.new(@words, @registry).call
          Terminal.exit 1 if failed.any?
        end

        def unpainted?
          terms = @sentence.terms
          return false unless terms.size == 2

          terms.any? { |term| term.kind == 'ls' && !term.minus? } &&
            terms.any? { |term| term.minus? && term.kind == 'color' }
        end

        def own
          id = ENV['CLAUDE_CODE_SESSION_ID']
          job = Dude::Dudes::Paint.job_of(id)
          Terminal.abort Dude::Local::Block::NO_SESSION unless job

          @color ? Dude::Dudes::Paint.new(id, @color).call : show(job, id)
        end

        def show(job, id)
          name = job[:color] || 'default'
          colors = Dude::Dudes::Lists::SessionColors.new([job])
          Terminal.puts colors.paint(name, id)
        end

        def paint(dude)
          painted = dude.id && Dude::Dudes::Paint.new(dude.id, @color).call
          Power::Attempt.found(dude.name, painted)
        end
      end
    end
  end
end
