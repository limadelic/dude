require 'json'
require 'fileutils'
require_relative 'unknown'
require_relative '../transcript/dude_registry'
require_relative '../job/state_file'
require_relative '../job/find'
require_relative 'label'

module Dude
  module Dom
    class Move
      def initialize(dom, name, place: nil, job: nil)
        @dom = dom
        @name = name
        @place = place
        @job = job
      end

      def call
        label = @place || link
        state_path = job_path
        id = JSON.parse(File.read(state_path))['sessionId']
        relocate(label, state_path, id)
      end

      def check = job_path

      private

      def link
        Label.new(@dom, Transcript::DudeRegistry.new.tap(&:load)).call
      end

      def relocate(label, state_path, id)
        transcript = "#{target_for(label)}/#{id}.jsonl"
        move(id, target_for(label)) unless File.exist?(transcript)
        update(state_path, state_fields(label, transcript))
        sessions(id).each { |path| update(path, session_fields(label)) }
      end

      def target_for(label)
        "#{claude}/projects/#{label.gsub(%r{[/.]}, '-')}"
      end

      def state_fields(label, transcript)
        { 'cwd' => label, 'originCwd' => label, 'linkScanPath' => transcript }
      end

      def session_fields(label)
        { 'cwd' => label, 'nameSource' => 'user' }
      end

      def claude
        "#{Dir.home}/.claude"
      end

      def job_path
        return "#{claude}/jobs/#{@job}/state.json" if @job

        path = Dude::Job::Find.new('name', @name).call
        return path if path
        raise Unknown, "failed: #{@name} is off" if roster.key?(@name)

        raise Unknown, "dom error: no job named #{@name}"
      end

      def roster = Transcript::DudeRegistry.new.tap(&:load).roster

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

      def update(path, changes)
        Dude::Job::StateFile.new(path).merge(changes)
      end

      def sessions(id)
        Dir.glob("#{claude}/sessions/*.json").select do |path|
          JSON.parse(File.read(path))['sessionId'] == id
        end
      end
    end
  end
end
