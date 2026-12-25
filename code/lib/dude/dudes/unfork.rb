require 'fileutils'
require_relative '../local/resolver'
require_relative 'home'
require_relative 'roster'

module Dude
  module Dudes
    class Unfork
      def initialize(name, new_name, dom, registry)
        @new = new_name
        @dom = dom
        @registry = registry
        @row = registry.roster[name]
      end

      def call
        return unless fork?

        home = Home.new(@registry.doms.dig(@dom, 'path'), @dom, @new)
        home.make
        move_local(home.path)
        Roster.new.unfork('silos', @new, home.path)
      end

      private

      def fork? = @row.key?('fork') && !@new.include?('⑂')

      def move_local(home)
        local = Local::Resolver.fork_path(parent_home, @row['fork'])
        return unless File.exist?(local)

        FileUtils.mv(local, File.join(home, 'CLAUDE.local.md'))
      end

      def parent_home = @registry.roster.dig(@row['parent'], 'home')
    end
  end
end
