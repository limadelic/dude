require_relative '../../../minion'
require_relative '../../../minion/bash/timer'
require_relative '../../../usage/disk/launcher'
require_relative '../sentence'

module Dude
  module Interface
    module Grammar
      module Entry
        class MinionSentence
          Grammar = Interface::Grammar
          Usage = Dude::Usage
          Disk = Usage::Disk
          Launcher = Disk::Launcher
          Bash = Minion::Bash
          Timer = Bash::Timer
          include Grammar

          def self.shapes = [['timer', :number, :number], [:name], []]

          def initialize(words, _registry)
            @sentence = Sentence.new(words)
          end

          def call
            return Timer.new(*@sentence.words.drop(1)).call if timer?

            Minion.new(name).run
            start_disk
          end

          private

          def timer? = @sentence.words.first == 'timer'

          def start_disk
            Launcher.new.start
          rescue StandardError
            nil
          end

          def name
            return @sentence.words.join(' ') if @sentence.words.any?

            @sentence.terms.first&.name
          end
        end
      end
    end
  end
end
