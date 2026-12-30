require_relative 'folder'
require_relative 'store'
require_relative '../roster'
require_relative '../../terminal'

module Dude
  module Dudes
    module Dom
      class Creation
        Roster = Dudes::Roster

        def initialize(
          name, emoji, registry, folder = Folder.new, roster = Roster.new
        )
          @name = name
          @emoji = emoji
          @registry = registry
          @folder = folder
          @roster = roster
        end

        def call
          return failed("#{@name} is there already") if taken?

          make
        end

        private

        def taken?
          @registry.retired.doms.key?(@name)
        end

        def make
          @folder.link(links)
          @roster.add('doms', @name, row)
          Terminal.puts "made: #{Store.header({ 'emoji' => @emoji }, @name)}"
        end

        def links
          [[@folder.path, @name], [@name, "#{@name}  #{@emoji}"]]
        end

        def row
          { 'label' => label, 'path' => @folder.path }
        end

        def label = "~/dom/#{@name}  #{@emoji}"

        def failed(text)
          Terminal.puts text
          Terminal.exit 1
        end
      end
    end
  end
end
