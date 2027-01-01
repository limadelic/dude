require_relative '../env'
require_relative '../files'
require_relative '../claude/session'
require_relative 'text'
require_relative 'location'
require_relative 'section/index'
require_relative '../dudes/dom/don'
require_relative 'folder'
require_relative '../dudes/locator'
require_relative '../dudes/birth/forks/local_path'
require_relative '../dudes/moves/trash/fork/restore'

module Dude
  module Local
    class Resolver
      Session = Claude::Session
      Don = Dudes::Dom::Don
      Locator = Dudes::Locator
      Index = Section::Index
      LocalPath = Dudes::Birth::Forks::LocalPath
      Restore = Dudes::Moves::Trash::Fork::Restore

      FORK = / ⑂ (.+)\z/
      ROOT = 'CLAUDE.local.md'

      def self.fork_path(folder, fork)
        LocalPath.path(folder, fork)
      end

      def self.path_of(name, known: nil)
        new({ 'name' => name, 'known' => known }, Env.claude).path
      end

      def self.parent_path(name) = path_of(name, known: true)

      def initialize(input, claude)
        @input = input
        @claude = claude
      end

      def path
        return unless root

        found = locate || root_local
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
        Files.realpath(@input['cwd'].to_s)
      rescue SystemCallError
        nil
      end

      def indexed(candidates, root = home)
        entry = table(root).entry(candidates) if root
        Env.expand(entry.strip, root) if entry
      end

      def indexed_key(root = home) = table(root).key(candidates)

      def line(key, root = home) = table(root).line(key)

      def parent
        return unless fork
        return folder if folder
        return if listed? || !home
        return owner unless base.include?('.')

        Locator.new(home, base).idol
      end

      def dude_dir
        return if fork || base.empty?

        dir = folder || found_home
        location.real(dir) if dir
      end

      def don_local
        return if fork || base.empty? || listed?

        File.join(home, ROOT) if Don.new(home).name == base
      end

      def owner
        return home if base == File.basename(home)

        dir = Locator.new(home, base).owner || indexed_home
        Files.realpath(dir) if dir
      end

      private

      def folder = Folder.new(name, known: @input['known']).path

      def listed? = Folder.new(name, known: @input['known']).listed?

      def root_local
        File.join(root, ROOT) unless fork
      end

      def found_home
        Locator.new(home, base).found unless listed?
      end

      def indexed_home
        home if indexed_key
      end

      def locate
        owner_index || indexed([name], root) || fork_local ||
          don_local || idol_local
      end

      def owner_index
        indexed(candidates, parent) if parent
      end

      def fork_local
        return unless parent

        path = Resolver.fork_path(parent, fork)
        Restore.new(base, parent, path).call
        path
      end

      def idol_local
        File.join(dude_dir, ROOT) if dude_dir
      end

      def table(root)
        file = File.join(root, ROOT)
        Index.new(Files.exist?(file) ? Text.read(file) : '')
      end

      def location
        Location.new(@input['cwd'])
      end
    end
  end
end
