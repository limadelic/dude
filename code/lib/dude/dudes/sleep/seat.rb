require_relative '../roster'
require_relative '../parentage'
require_relative '../dom/assignment'
require_relative '../dom/store'

module Dude
  module Dudes
    module Sleep
      class Seat < Roster
        include Dom
        MARK = Parentage::MARK

        def call(name, id, row = {}, doms = Store.new.load)
          return if name.include?(MARK)

          dom = Assignment.new(doms).dom_of(row)
          write('dudes', [name]) do |data|
            data['dudes'][name] ||= {
              'id' => id, 'type' => 'solo', 'dom' => dom
            }.compact
          end
        end
      end
    end
  end
end
