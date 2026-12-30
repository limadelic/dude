require_relative '../../../minion'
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
          include Grammar

          def self.shapes = [[:name], []]

          def initialize(words, _registry)
            @sentence = Sentence.new(words)
          end

          def call
            Minion.new(name).run
            start_disk
          end

          private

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
