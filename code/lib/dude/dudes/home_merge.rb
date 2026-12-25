require 'fileutils'

module Dude
  module Dudes
    class HomeMerge
      LOCAL = 'CLAUDE.local.md'

      def initialize(from, to)
        @from = from
        @to = to
      end

      def call
        return merge(@from, @to) if File.exist?(@to)

        FileUtils.mkdir_p(File.dirname(@to))
        FileUtils.mv(@from, @to)
      end

      private

      def merge(from, to)
        Dir.children(from).each do |name|
          entry(File.join(from, name), File.join(to, name))
        end
        Dir.rmdir(from) if Dir.empty?(from)
      end

      def entry(from, to)
        return FileUtils.mv(from, to) unless File.exist?(to)
        return merge(from, to) if File.directory?(from) && File.directory?(to)

        keep(from, to)
      end

      def keep(from, to)
        name = File.basename(to)
        FileUtils.mv(to, "#{to}.bak") if name == LOCAL
        FileUtils.mv(from, name == LOCAL ? to : "#{to}.bak")
        puts "both had #{name}: the old one is #{name}.bak"
      end
    end
  end
end
