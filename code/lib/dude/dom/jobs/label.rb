require_relative '../unknown'

module Dude
  module Dom
    module Jobs
      class Label
        def initialize(dom, registry)
          @dom = dom
          @registry = registry
        end

        def call
          label = @registry.doms.dig(@dom, 'label')
          raise Unknown, "dom error: no label for #{@dom}" unless label

          File.expand_path(label)
        end
      end
    end
  end
end
