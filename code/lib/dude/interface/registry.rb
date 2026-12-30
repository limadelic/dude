require_relative '../dudes/roster/reader'

module Dude
  module Interface
    module Registry
      Reader = Dudes::Roster::Reader

      LOADED = Reader.new.tap(&:load)
    end
  end
end
