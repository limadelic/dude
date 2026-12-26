require 'thor'
require_relative 'help'

module Dude
  module Helpers
    class Command < Thor
      extend Help
    end
  end
end
