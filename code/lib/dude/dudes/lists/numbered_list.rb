require_relative 'list'
require_relative 'numbered'

module Dude
  module Dudes
    module Lists
      class NumberedList < List
        def call(type = nil, **query)
          text(Numbered.new(blocks(type, **query)).call)
        end
      end
    end
  end
end
