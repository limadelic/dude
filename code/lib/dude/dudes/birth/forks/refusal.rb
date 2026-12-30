require_relative '../name_taken'
require_relative '../../parentage'
require_relative '../../../claude/transcript/record'

module Dude
  module Dudes
    module Birth
      module Forks
        class Refusal
          Record = Claude::Transcript::Record
          include Birth

          def initialize(dude, name, registry, live)
            @dude = dude
            @name = name
            @registry = registry
            @live = live
          end

          def call
            return "#{@dude.name} is a fork" if fork?
            return "#{@dude.name} has no session" unless session?

            "#{@name} is there already" if taken?
          end

          private

          def fork? = Parentage.new(@registry.roster).fork?(@dude.name)

          def session? = @dude.id && Record.new(@dude.id).exist?

          def taken? = NameTaken.new(@name, @registry, @live).call
        end
      end
    end
  end
end
