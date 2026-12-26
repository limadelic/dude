require_relative 'roster'

module Dude
  module Dudes
    class Seat < Roster
      def call(name, id)
        write('silos', [name]) do |data|
          data['silos'][name] ||= { 'id' => id, 'type' => 'solo' }
        end
      end
    end
  end
end
