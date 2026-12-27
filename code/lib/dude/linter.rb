module Dude
  class Linter
    def self.run(argv)
      require 'eli'
      ::Eli::CLI.new(argv).run
    end
  end
end
