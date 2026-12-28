require_relative '../env'
require_relative '../files'
require_relative 'session'
require_relative 'text'
require_relative 'location'
require_relative 'index'
require_relative '../dom/don'
require_relative 'folder'
require_relative '../dudes/locator'

module Dude
  module Local
    def self.fork_mark(...) = Resolver.fork_mark(...)
    def self.resolver(...) = Resolver.new(...)
    def self.the_resolver = Resolver
    def self.root(...) = Resolver.root(...)

    class Resolver
      def self.fork_mark = FORK
      def self.root = ROOT

      FORK = / ⑂ (.+)\z/
      ROOT = 'CLAUDE.local.md'

      def self.fork_path(folder, fork)
        File.join(folder, "CLAUDE.local.#{fork}.md")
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
        File.expand_path(entry.strip, root) if entry
      end

      def indexed_key(root = home) = table(root).key(candidates)

      def line(key, root = home) = table(root).line(key)

      def parent
        return unless fork
        return folder if folder
        return if listed? || !home
        return owner unless base.include?('.')

        search.idol
      end

      def dude_dir
        return if fork || base.empty?

        dir = folder || found_home
        location.real(dir) if dir
      end

      def don_local
        return if fork || base.empty? || listed?

        File.join(home, ROOT) if Dom::Don.new(home).name == base
      end

      def owner
        return home if base == File.basename(home)

        dir = search.owner || indexed_home
        Files.realpath(dir) if dir
      end

      private

      def made_folder = Folder.new(name, known: @input['known'])

      def folder = made_folder.path

      def listed? = made_folder.listed?

      def root_local
        File.join(root, ROOT) unless fork
      end

      def found_home
        search.found unless listed?
      end

      def indexed_home
        home if indexed_key
      end

      def search = Dudes::Locator.new(home, base)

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
