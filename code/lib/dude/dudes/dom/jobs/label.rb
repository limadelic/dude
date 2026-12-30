require_relative '../../../env'
require_relative '../unknown'

module Dude
  module Dudes
    module Dom
      module Jobs
        class Label
          def initialize(dom, registry)
            @dom = dom
            @registry = registry
          end

          def call
            label = @registry.doms.dig(@dom, 'label')
            raise Unknown, "no label for #{@dom}" unless label

            Env.expand(label)
          end
        end
      end
    end
  end
end
