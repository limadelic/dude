require_relative '../../shell'

module Dude
  module Interface
    module Pomo
      class Launcher
        NAME = 'dude pomo timer'

        def start(&work) = Shell.background(NAME, &work)
      end
    end
  end
end
