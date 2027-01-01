require_relative '../../../dudes/lists/known'

module Dude
  module Interface
    module Grammar
      module Names
        class LiveName
          Known = Dudes::Lists::Known

          def initialize(registry)
            @registry = registry
          end

          def named?(name)
            Known.new(@registry).live.any? { |live| same?(live, name) }
          end

          def same?(live, name) = live == name || live.end_with?(" ⑂ #{name}")
        end
      end
    end
  end
end
