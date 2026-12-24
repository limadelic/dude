require 'thor'
require_relative '../minion'

module Dude
  module Helpers
    class MinionCommand < Thor::Group
      HELP = 'Hook: a dude sends the minion'.freeze

      argument :name, optional: true

      def hook = Dude::Minion.new(name).run
    end
  end
end
