require 'fileutils'
require 'tmpdir'
require_relative '../homes'

module Dude
  module Dudes
    class Home
      def initialize(folder, dom, name)
        @folder = folder
        @dom = dom
        @name = name
      end

      def path
        Homes.existing(@folder, @name)
      end

      def self.files(name, dom)
        who = dom ? "You are #{name}, a solo of #{dom}." : "You are #{name}."
        { 'CLAUDE.md' => "#{who}\n", 'CLAUDE.local.md' => "# #{name}\n" }
      end

      def make
        @made_claude = !File.exist?(claude)
        FileUtils.mkdir_p(path)
        Home.files(@name, @dom).each { write(_1, _2) }
      end

      def discard
        return unless File.exist?(path)

        FileUtils.mv(path, Dir.mktmpdir)
        Dir.rmdir(parent) if Dir.empty?(parent)
        Dir.rmdir(claude) if @made_claude && Dir.empty?(claude)
      end

      def parent = File.dirname(path)

      private

      def claude = File.join(@folder, '.claude')

      def write(file, text)
        File.write(File.join(path, file), text)
      end
    end
  end
end
