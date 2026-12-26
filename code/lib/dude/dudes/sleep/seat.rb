require_relative '../roster'
require_relative '../../dom/assignment'
require_relative '../../dom/store'

module Dude
  module Dudes
    module Sleep
      class Seat < Roster
        def call(name, id, row = {}, doms = Dom::Store.new.load)
          return if name.include?(Dom::Assignment::FORK)

          dom = Dom::Assignment.new(doms).dom_of(row)
          write('silos', [name]) do |data|
            data['silos'][name] ||= {
              'id' => id, 'type' => 'solo', 'dom' => dom
            }.compact
          end
        end
      end
    end
  end
end
