require_relative '../roster'

module Dude
  module Dudes
    module Forks
      class Row
        def initialize(name, dude, suffix)
          @name = name
          @dude = dude
          @suffix = suffix
        end

        def add(id = nil)
          Roster.new.add('silos', @name, row(id))
        end

        def drop = Roster.new.drop('silos', @name)

        private

        def row(id)
          {
            'dom' => @dude.dom, 'parent' => @dude.name, 'fork' => @suffix,
            'id' => id
          }.compact
        end
      end
    end
  end
end
