require_relative 'back'
require_relative 'rows'

module Dude
  module Dudes
    module Moves
      class Trash
        class Dom
          Back = Trash::Back
          Rows = Trash::Rows

          def initialize(dom, registry, rows: Rows.new)
            @dom = dom
            @registry = registry
            @rows = rows
          end

          def call
            @rows.dom_names(@dom).select { |name|
              Back.new(name, @registry).call
            }
          end
        end
      end
    end
  end
end
