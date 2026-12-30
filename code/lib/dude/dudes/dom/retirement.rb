require_relative '../roster'
require_relative 'store'
require_relative '../../terminal'

module Dude
  module Dudes
    module Dom
      class Retirement
        Roster = Dudes::Roster

        def initialize(name, registry)
          @name = name
          @registry = registry
        end

        def remove
          Roster.new.remove('doms', @name)
          Terminal.puts "removed: #{text}"
        end

        def restore
          return unless marked?

          Roster.new.restore('doms', @name)
          Terminal.puts "back: #{text}"
        end

        private

        def marked?
          @registry.doms.dig(@name, 'removed')
        end

        def text
          Store.header({ 'emoji' => Store.icon(@name, @registry.doms) }, @name)
        end
      end
    end
  end
end
