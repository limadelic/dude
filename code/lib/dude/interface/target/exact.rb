require_relative '../../filters'
require_relative '../../dudes/parentage'
require_relative '../../grammar/sentence'
require_relative '../../dudes/no_dude'

module Dude
  module Interface
    module Target
      class Exact
        NAMED = Filters::NAMED
        Parentage = Dudes::Parentage
        NoDude = Dudes::NoDude

        def initialize(roster, names = roster.keys)
          @roster = roster
          @names = names
          @parentage = Parentage.new(roster)
        end

        def self.refuse(type, name)
          raise NoDude, "no dude named #{name}" if type == NAMED

          raise Refusal, "no #{type} named #{name}"
        end

        def verify!(type, name)
          self.class.refuse(type, name) unless known?(type, name)
        end

        private

        def known?(type, name)
          return fork?(name) if type == 'fork'

          @roster.any? do |dude, data|
            data['type'] == type && @parentage.named?(dude, name, false)
          end
        end

        def fork?(name)
          @names.any? { |dude| @parentage.fork_named?(dude, name) }
        end
      end
    end
  end
end
