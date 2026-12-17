require_relative 'session'
require_relative 'text'
require_relative 'location'
require_relative '../dom/don'

module Dude
  module Local
    class Resolver
      FORK = / ⑂ (.+)\z/
      ROOT = 'CLAUDE.local.md'
      LOCALS = /^# Locals\n(.*?)(?=^#+(\s|$)|\z)/m
      ROW = /^- ([^:\n]+): (.+)$/

      def self.silo(name)
        name.sub(FORK, '').split('.').last.to_s
      end

      def initialize(input, claude)
        @input = input
        @claude = claude
      end

      def path
        return unless home

        found = indexed(name) || fork_local || don_local || idol_local
        return location.real(found) if found

        location.real(File.join(home, ROOT)) unless fork
      end

      def name
        Session.new(@input['session_id'], @claude).name.to_s
      end

      def fork
        name[FORK, 1]
      end

      def base
        name.sub(FORK, '')
      end

      def home
        File.realpath(@input['cwd'])
      rescue SystemCallError
        nil
      end

      def index(root = home)
        locals(root).scan(ROW).to_h
      end

      def indexed(key, root = home)
        entry = index(root)[key]
        File.expand_path(entry.strip, root) if entry && !key.empty?
      end

      def parent
        return unless fork
        return owner unless base.include?('.')

        idol_home if File.directory?(idol_home)
      end

      def silo_dir
        return if fork || base.empty?

        dir = [full_home, idol_home, user_idol_home].find { |path| silo?(path) }
        File.realpath(dir) if dir
      end

      def owner
        return home if base == File.basename(home)

        dir = [
          File.join(File.dirname(home), base),
          File.join(home, '.claude', 'silos', base)
        ].find { |path| File.exist?(File.join(path, ROOT)) }
        File.realpath(dir) if dir
      end

      private

      def idol_home
        File.join(home, '.claude', 'silos', self.class.silo(name))
      end

      def user_idol_home
        File.join(Dir.home, '.claude', 'silos', self.class.silo(name))
      end

      def fork_local
        return unless fork
        return dotted_fork_local if base.include?('.')

        parent = owner
        return unless parent

        parent_fork_local(parent)
      end

      def dotted_fork_local
        parent_fork_local(idol_home) if File.directory?(idol_home)
      end

      def parent_fork_local(parent)
        indexed(name, parent) || indexed(fork, parent) ||
          File.join(parent, local_name(fork))
      end

      def local_name(fork)
        "CLAUDE.local.#{fork}.md"
      end

      def don_local
        return if fork || base.empty?

        File.join(home, ROOT) if Dom::Don.new(home).name == base
      end

      def idol_local
        File.join(silo_dir, ROOT) if silo_dir
      end

      def full_home
        File.join(home, '.claude', 'silos', base)
      end

      def silo?(dir)
        File.directory?(dir) || File.exist?(File.join(dir, ROOT))
      end

      def locals(root)
        file = File.join(root, ROOT)
        File.exist?(file) ? Text.read(file)[LOCALS, 1].to_s : ''
      end

      def location
        Location.new(@input['cwd'])
      end
    end
  end
end
