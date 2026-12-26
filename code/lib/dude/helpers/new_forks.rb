require_relative '../dom/sort'
require_relative '../dudes/claude'
require_relative '../dudes/fork_start'
require_relative '../dudes/name_taken'
require_relative '../dudes/paint'
require_relative '../dudes/parentage'
require_relative '../dudes/roster'
require_relative '../dudes/start_folder'
require_relative '../dudes/transcript_file'
require_relative '../dudes/transcript_wait'
require_relative '../local/resolver'
require_relative '../loops/agents'

module Dude
  module Helpers
    class NewForks
      def initialize(dudes, suffix, registry)
        @dudes = dudes
        @suffix = suffix
        @registry = registry
        @live = Loops::Agents.new.rows('--all')
      end

      def call = @dudes.reject { |dude| fork(dude) }

      private

      def fork(dude)
        name = "#{dude.name} ⑂ #{@suffix}"
        return refuse(dude) if parentage.fork?(dude.name)
        return no_session(dude) unless session?(dude)
        return taken(name) if taken?(name)

        add(dude, name)
      end

      def add(dude, name)
        Dude::Dudes::Roster.new.add('silos', name, row(dude))
        local(name)
        made(dude, name, start(dude, name))
        true
      end

      def made(dude, name, id)
        fail_same(name) if id == dude.id
        Dude::Dudes::Roster.new.add('silos', name, with_id(dude, id))
        Dude::Dudes::TranscriptWait.new(id).call
        beside(dude, id)
        puts "made: #{name}"
      end

      def beside(dude, id)
        color = Dude::Dudes::Paint.job_of(dude.id)&.dig(:color)
        Dude::Dudes::Paint.new(id, color).call if color
        Dude::Dom::Sort.new(dude.dom).call if dude.dom
      end

      def fail_same(name)
        raise Dude::Dudes::Claude::Failed, "#{name} got no own session"
      end

      def with_id(dude, id) = row(dude).merge('id' => id)

      def start(dude, name)
        Dude::Dudes::ForkStart.new(name, folder(dude), dude, @registry).call
      end

      def folder(dude)
        home = Dude::Dudes::StartFolder.of(dude.name, dude.dom, @registry)
        raise Dude::Dudes::Claude::Failed, 'no folder' unless home

        File.expand_path(home)
      end

      def local(name)
        path = Dude::Local::Resolver.path_of(name, known: true)
        return unless path && File.directory?(File.dirname(path))
        return if File.exist?(path)

        File.write(path, "# #{name}\n")
      end

      def taken?(name)
        Dude::Dudes::NameTaken.new(name, @registry, @live).call
      end

      def taken(name)
        warn "failed: #{name} is there already"
        false
      end

      def refuse(dude)
        warn "failed: #{dude.name} is a fork"
        false
      end

      def session?(dude)
        dude.id && Dude::Dudes::TranscriptFile.new(dude.id).exist?
      end

      def no_session(dude)
        warn "failed: no session: #{dude.name}"
        false
      end

      def row(dude)
        { 'dom' => dude.dom, 'parent' => dude.name, 'fork' => @suffix }.compact
      end

      def parentage = Dude::Dudes::Parentage.new(@registry.roster)
    end
  end
end
