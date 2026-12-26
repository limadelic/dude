require 'fileutils'
require_relative 'store'
require_relative '../dudes/roster'

module Dude
  module Dom
    class Creation
      def initialize(name, emoji, registry)
        @name = name
        @emoji = emoji
        @registry = registry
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
        FileUtils.mkdir_p(dir)
        links.each { |target, link| File.symlink(target, File.join(dir, link)) }
        Dudes::Roster.new.add('doms', @name, row)
        puts "made: #{Store.header({ 'emoji' => @emoji }, @name)}"
      end

      def links
        [[Dir.pwd, @name], [@name, "#{@name}  #{@emoji}"]]
      end

      def row
        { 'label' => label, 'path' => Dir.pwd }
      end

      def label = "~/dom/#{@name}  #{@emoji}"

      def dir = File.join(Dir.home, 'dom')

      def failed(text)
        puts "failed: #{text}"
        exit 1
      end
    end
  end
end
