require 'json'
require 'fileutils'
require_relative 'unknown'
require_relative '../transcript/dude_registry'
require_relative '../job/state_file'
require_relative '../job/find'
require_relative 'label'
require_relative 'live_session'

module Dude
  module Dom
    class Move
      def initialize(dom, name, place = nil)
        @dom = dom
        @name = name
        @place = place
      end

      def call
        label = @place || link
        state_path = job_path
        id = JSON.parse(File.read(state_path))['sessionId']
        relocate(label, state_path, id)
      end

      private

      def link
        Label.new(@dom, Transcript::DudeRegistry.new.tap(&:load)).call
      end

      def relocate(label, state_path, id)
        transcript = "#{target_for(label)}/#{id}.jsonl"
        move(id, target_for(label)) unless File.exist?(transcript)
        fields = state_fields(label, transcript)
        Dude::Job::StateFile.new(state_path).merge(fields)
        LiveSession.new(id).move(label)
      end

      def target_for(label)
        "#{claude}/projects/#{label.gsub(%r{[/.]}, '-')}"
      end

      def state_fields(label, transcript)
        { 'cwd' => label, 'originCwd' => label, 'linkScanPath' => transcript }
      end

      def claude
        "#{Dir.home}/.claude"
      end

      def job_path
        path = Dude::Job::Find.new('name', @name).call
        raise Unknown, "dom error: no job named #{@name}" unless path

        path
      end

      def move(id, target)
        source = source_for(id)
        FileUtils.mkdir_p(target)
        relink(source, "#{target}/#{id}.jsonl")
        dir = "#{File.dirname(source)}/#{id}"
        relink(dir, "#{target}/#{id}") if File.directory?(dir)
      end

      def source_for(id)
        source = Dir.glob("#{claude}/projects/*/#{id}.jsonl").find do |path|
          !File.symlink?(path)
        end
        raise Unknown, "dom error: no transcript for #{id}" unless source

        source
      end

      def relink(from, to)
        FileUtils.mv(from, to)
        File.symlink(to, from)
      end
    end
  end
end
