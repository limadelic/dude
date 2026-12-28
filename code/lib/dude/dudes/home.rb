require_relative '../homes'
require_relative '../files'

module Dude
  module Dudes
    class Home
      def initialize(folder, dom, name, files: Files)
        @folder, @dom, @name = folder, dom, name
        @files = files
        @made = {}
        @new = {}
      end

      def self.there?(path) = Files.exist?(path)

      def path
        Homes.existing(@folder, @name, files: @files)
      end

      def self.files(name, dom)
        who = dom ? "You are #{name}, a solo of #{dom}." : "You are #{name}."
        { 'CLAUDE.md' => "#{who}\n", 'CLAUDE.local.md' => "# #{name}\n" }
      end

      def make
        @made = missing
        @new = Home.files(@name, @dom).reject { |file, _| there?(file) }
        @files.mkdir_p(path)
        @new.each { write(_1, _2) }
      end

      def discard
        return unless @files.exist?(path)
        return drop_new unless @made[:home]

        @files.mv(path, @files.mktmpdir)
        made_dirs.each { @files.rmdir(_1) if @files.empty?(_1) }
      end

      def parent = File.dirname(path)

      private

      def missing
        {
          claude: !@files.exist?(claude), parent: !@files.directory?(parent),
          home: !@files.exist?(path)
        }
      end

      def made_dirs
        [(parent if @made[:parent]), (claude if @made[:claude])].compact
      end

      def there?(file) = @files.exist?(File.join(path, file))

      def drop_new = @new.each_key { @files.delete(File.join(path, _1)) }

      def claude = File.join(@folder, '.claude')

      def write(file, text)
        @files.write(File.join(path, file), text)
      end
    end
  end
end
