require_relative 'session'
require_relative 'text'
require_relative 'location'
require_relative 'index'
require_relative '../dom/don'
require_relative 'folder'

module Dude
  module Local
    class Resolver
      FORK = / ⑂ (.+)\z/
      ROOT = 'CLAUDE.local.md'

      def self.silo(name) = name.sub(FORK, '').split('.').last.to_s

      def self.fork_path(folder, fork)
        File.join(folder, "CLAUDE.local.#{fork}.md")
      end

      def self.path_of(name)
        new({ 'name' => name }, "#{Dir.home}/.claude").path
      end

      def initialize(input, claude)
        @input = input
        @claude = claude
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
        File.realpath(@input['cwd'].to_s)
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

        idol_home if File.directory?(idol_home)
      end

      def silo_dir
        return if fork || base.empty?

        dir = folder || (silo_homes.find { |path| silo?(path) } unless listed?)
        location.real(dir) if dir
      end

      def don_local
        return if fork || base.empty? || listed?

        File.join(home, ROOT) if Dom::Don.new(home).name == base
      end

      def owner
        return home if base == File.basename(home)

        dir = owner_dir || (home if indexed_key)
        File.realpath(dir) if dir
      end

      private

      def folder = Folder.new(name).path

      def listed? = Folder.new(name).listed?

      def owner_dir
        [
          File.join(File.dirname(home), base),
          File.join(home, '.claude', 'silos', base)
        ].find { |path| File.exist?(File.join(path, ROOT)) }
      end

      def idol_home
        File.join(home, '.claude', 'silos', self.class.silo(name))
      end

      def silo_homes
        [
          File.join(home, '.claude', 'silos', base), idol_home,
          File.join(Dir.home, '.claude', 'silos', self.class.silo(name))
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
        File.join(silo_dir, ROOT) if silo_dir
      end

      def silo?(dir)
        File.directory?(dir) || File.exist?(File.join(dir, ROOT))
      end

      def table(root)
        file = File.join(root, ROOT)
        Index.new(File.exist?(file) ? Text.read(file) : '')
      end

      def location
        Location.new(@input['cwd'])
      end
    end
  end
end
