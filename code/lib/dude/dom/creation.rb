require 'fileutils'
require_relative 'store'
require_relative '../silo/roster'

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
        File.symlink(Dir.pwd, File.join(dir, @name))
        File.symlink(@name, File.join(dir, "#{@name}#{@emoji}"))
        Silo::Roster.new.add('doms', @name, row)
        puts "made: #{Store.header({ 'label' => label }, @name)}"
      end

      def row
        { 'label' => label, 'path' => Dir.pwd }
      end

      def label = "~/dom/#{@name}#{@emoji}"

      def dir = File.join(Dir.home, 'dom')

      def failed(text)
        puts "failed: #{text}"
        exit 1
      end
    end
  end
end
