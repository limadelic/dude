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
        @made = {}
        @new = {}
      end

      def path
        Homes.existing(@folder, @name)
      end

      def self.there?(path) = File.exist?(path)

      def self.files(name, dom)
        who = dom ? "You are #{name}, a solo of #{dom}." : "You are #{name}."
        { 'CLAUDE.md' => "#{who}\n", 'CLAUDE.local.md' => "# #{name}\n" }
      end

      def make
        @made = {
          claude: !File.exist?(claude), parent: !Dir.exist?(parent),
          home: !File.exist?(path)
        }
        @new = Home.files(@name, @dom).reject { |file, _| there?(file) }
        FileUtils.mkdir_p(path)
        @new.each { write(_1, _2) }
      end

      def discard
        return unless File.exist?(path)
        return drop_new unless @made[:home]

        FileUtils.mv(path, Dir.mktmpdir)
        made_dirs.each { Dir.rmdir(_1) if Dir.empty?(_1) }
      end

      def parent = File.dirname(path)

      private

      def made_dirs
        [(parent if @made[:parent]), (claude if @made[:claude])].compact
      end

      def there?(file) = File.exist?(File.join(path, file))

      def drop_new = @new.each_key { File.delete(File.join(path, _1)) }

      def claude = File.join(@folder, '.claude')

      def write(file, text)
        File.write(File.join(path, file), text)
      end
    end
  end
end
