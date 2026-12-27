require_relative 'session'
require_relative 'text'
require_relative 'location'
require_relative 'index'
require_relative '../dom/don'
require_relative 'folder'
require_relative '../homes'

module Dude
  module Local
    class Resolver
      FORK = / ⑂ (.+)\z/
      ROOT = 'CLAUDE.local.md'

      def self.dude(name) = name.sub(FORK, '').split('.').last.to_s

      def self.fork_path(folder, fork)
        File.join(folder, "CLAUDE.local.#{fork}.md")
      end

      def self.path_of(name, known: nil)
        new({ 'name' => name, 'known' => known }, "#{Dir.home}/.claude").path
      end

      def self.parent_path(name) = path_of(name, known: true)

      def initialize(input, claude, files: File)
        @input = input
        @claude = claude
        @files = files
      end

      def path
        return unless root

        found = locate || (File.join(root, ROOT) unless fork)
        location.real(found) if found
      end

      def root = folder || (home unless listed?)

      def name
        @input['name'] || Session.new(@input['session_id'], @claude).name.to_s
      end

      def fork = name[FORK, 1]

      def candidates = [name, fork].compact

      def base = name.sub(FORK, '')

      def home
        @files.realpath(@input['cwd'].to_s)
      rescue SystemCallError
        nil
      end

      def indexed(candidates, root = home)
        entry = table(root).entry(candidates) if root
        File.expand_path(entry.strip, root) if entry
      end

      def indexed_key(root = home) = table(root).key(candidates)

      def line(key, root = home) = table(root).line(key)

      def parent
        return unless fork
        return folder if folder
        return if listed? || !home
        return owner unless base.include?('.')

        idol_home if @files.directory?(idol_home)
      end

      def dude_dir
        return if fork || base.empty?

        dir = folder || (dude_homes.find { |path| dude?(path) } unless listed?)
        location.real(dir) if dir
      end

      def don_local
        return if fork || base.empty? || listed?

        File.join(home, ROOT) if Dom::Don.new(home).name == base
      end

      def owner
        return home if base == File.basename(home)

        dir = owner_dir || (home if indexed_key)
        @files.realpath(dir) if dir
      end

      private

      def folder = Folder.new(name, known: @input['known']).path

      def listed? = Folder.new(name, known: @input['known']).listed?

      def owner_dir
        [
          File.join(File.dirname(home), base),
          Homes.existing(home, base, files: @files)
        ].find { |path| @files.exist?(File.join(path, ROOT)) }
      end

      def idol_home
        Homes.existing(home, self.class.dude(name), files: @files)
      end

      def dude_homes
        [
          Homes.existing(home, base, files: @files), idol_home,
          Homes.existing(Dir.home, self.class.dude(name), files: @files)
        ]
      end

      def locate
        owner_index || indexed([name], root) || fork_local ||
          don_local || idol_local
      end

      def owner_index
        indexed(candidates, parent) if parent
      end

      def fork_local
        Resolver.fork_path(parent, fork) if parent
      end

      def idol_local
        File.join(dude_dir, ROOT) if dude_dir
      end

      def dude?(dir)
        @files.directory?(dir) || @files.exist?(File.join(dir, ROOT))
      end

      def table(root)
        file = File.join(root, ROOT)
        Index.new(@files.exist?(file) ? Text.read(file) : '')
      end

      def location
        Location.new(@input['cwd'])
      end
    end
  end
end
