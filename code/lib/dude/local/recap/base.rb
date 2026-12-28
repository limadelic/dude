require_relative '../../status_line/status_file'

module Dude
  module Local
    module Recap
      class Base
        include StatusLine

        def initialize(session, file = StatusFile)
          @session = session
          @file = file
        end

        def forget
          home = @file.home
          status = @file.load(home)
          bases = status['base']
          return unless bases.is_a?(Hash) && bases.key?(@session)

          @file.save(home, status.merge('base' => bases.except(@session)))
        end
      end
    end
  end
end
