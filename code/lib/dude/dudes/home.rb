require_relative 'place'
require_relative '../files'
require_relative 'birth/forks/local_path'

module Dude
  module Dudes
    class Home
      LocalPath = Birth::Forks::LocalPath

      def initialize(folder, dom, name)
        @folder, @dom, @name = folder, dom, name
        @made = {}
        @new = {}
      end

      def path
        Place.existing(@folder, @name)
      end

      def self.taken?(folder)
        return false unless Files.exist?(folder)

        Files.entries(folder).any? { LocalPath.fork_of(_1).nil? }
      end

      def self.files(name, dom)
        who = dom ? "You are #{name}, a solo of #{dom}." : "You are #{name}."
        { 'CLAUDE.md' => "#{who}\n", 'CLAUDE.local.md' => "# #{name}\n" }
      end

      def make
        @made = missing
        @new = Home.files(@name, @dom).reject { |file, _| there?(file) }
        Files.mkdir_p(path)
        @new.each { write(_1, _2) }
      end

      def discard
        return unless Files.exist?(path)
        return drop_new unless @made[:home]

        Files.mv(path, Files.mktmpdir)
        made_dirs.each { Files.rmdir(_1) if Files.empty?(_1) }
      end

      def parent = File.dirname(path)

      private

      def missing
        {
          claude: !Files.exist?(claude), parent: !Files.directory?(parent),
          home: !Files.exist?(path)
        }
      end

      def made_dirs
        [(parent if @made[:parent]), (claude if @made[:claude])].compact
      end

      def there?(file) = Files.exist?(File.join(path, file))

      def drop_new = @new.each_key { Files.delete(File.join(path, _1)) }

      def claude = File.join(@folder, '.claude')

      def write(file, text)
        Files.write(File.join(path, file), text)
      end
    end
  end
end
