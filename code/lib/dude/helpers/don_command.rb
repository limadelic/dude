require 'thor'
require_relative '../dom/store'
require_relative '../silo/list'

module Dude
  module Helpers
    class DonCommand < Thor
      default_task :list

      desc "list DOM", "Show the don of a dom"
      def list(dom = nil)
        abort "Usage: dude don DOM" unless dom

        Dude::Dom::Store.new(Dude::Helpers.registry).verify!(dom)
        puts Dude::Silo::List.new.dons(dom)
      end
    end
  end
end
