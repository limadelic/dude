require_relative '../../../env'
require_relative '../../../terminal'
require_relative '../../../dudes/no_dude'
require_relative '../../grammar/names/default_name'
require_relative '../../grammar/name'
require_relative '../../grammar/sentence'
require_relative '../../../dudes/paint'
require_relative '../../../local/block'
require_relative '../../../dudes/lists/session_colors'
require_relative '../../../dudes/talk/attempt'
require_relative '../../target/selection'
require_relative '../../target/targets'
require_relative '../usage'

module Dude
  module Interface
    module Commands
      module Acts
        class ColorCommand
          Grammar = Interface::Grammar
          Selection = Interface::Target::Selection
          NoDude = Dudes::NoDude
          include Usage
          SessionColors = Dudes::Lists::SessionColors
          Paint = Dudes::Paint
          COLOR = Paint::COLOR
          Targets = Interface::Target::Targets
          Sentence = Grammar::Sentence
          Attempt = Dudes::Talk::Attempt
          Block = Local::Block
          include Grammar::Names
          TARGET = DefaultName::TARGET
          DEFAULT = Grammar::Name::DEFAULT

          SHAPES = [[COLOR], []]

          def self.shapes = SHAPES

          def initialize(words, registry)
            @words = words
            @registry = registry
            @sentence = Sentence.new(words)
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

          def outside? = Env.session.nil?

          def show_dude
            dude = default_dude
            raise NoDude.named(DEFAULT, @registry) unless dude

            job = Paint.job_of(dude.id)
            Terminal.abort Attempt.line(dude.name) unless job

            show(job, dude.id)
          end

          def default_dude
            Targets.new(TARGET, @registry, takeover: false).call.first
          end

          def paint_dudes
            needs_one(@sentence.terms) unless unpainted?
            dudes = Targets.new(@words, @registry).call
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
            id = Env.session
            job = Paint.job_of(id)
            Block.no_session unless job

            @color ? Paint.new(id, @color).call : show(job, id)
          end

          def show(job, id)
            name = job[:color] || 'default'
            colors = SessionColors.new([job])
            Terminal.puts colors.paint(name, id)
          end

          def paint(dude)
            painted = dude.id && Paint.new(dude.id, @color).call
            Attempt.found(dude.name, painted)
          end
        end
      end
    end
  end
end
