require_relative '../../../refusal'
require_relative '../../../dudes/parentage'
require_relative '../sentence'

module Dude
  module Interface
    module Grammar
      module Names
        class ForgottenMove
          Parentage = Dudes::Parentage

          def initialize(args, registry)
            @words = args
            @registry = registry
          end

          def check!
            return unless forgotten?

            raise Refusal, "move it with: dude #{name} mv dom #{target}"
          end

          private

          def forgotten?
            @words.size == 3 && @words[1] == 'dom' && dude? &&
              !Sentence.known?(target)
          end

          def dude? = @registry.roster.key?(name) || answering.size == 1

          def answering = Parentage.new(@registry.roster).answering(name)

          def name = @words.first.delete_prefix('@')

          def target = @words.last
        end
      end
    end
  end
end
