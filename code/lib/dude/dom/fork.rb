require 'json'
require 'fileutils'
require_relative 'unknown'
require_relative '../transcript/silo_registry'
require_relative 'label'
require_relative 'sort'

module Dude
  module Dom
    class Fork
      def initialize(dom, name)
        @dom = dom
        @name = name
      end

      def call
        label = link
        state_path = job_path
        id = JSON.parse(File.read(state_path))['sessionId']
        relocate(label, state_path, id)
        Sort.new(@dom).call
      end

      private

      def link
        Label.new(@dom, Transcript::SiloRegistry.new.tap(&:load)).call
      end

      def relocate(label, state_path, id)
        transcript = "#{target_for(label)}/#{id}.jsonl"
        move(id, target_for(label)) unless File.exist?(transcript)
        rewrite(state_path, state_fields(label, transcript))
        sessions(id).each { |path| rewrite(path, session_fields(label)) }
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
        path = Dir.glob("#{claude}/jobs/*/state.json").find do |state|
          JSON.parse(File.read(state))['name'] == @name
        end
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

      def sessions(id)
        Dir.glob("#{claude}/sessions/*.json").select do |path|
          JSON.parse(File.read(path))['sessionId'] == id
        end
      end

      def rewrite(path, changes)
        text = File.read(path)
        updated = JSON.parse(text).merge(changes)
        store(path, text, updated) unless updated == JSON.parse(text)
      end

      def store(path, text, json)
        File.write("#{path}.bak", text)
        File.write(path, dump(text, json))
      end

      def dump(text, json)
        pretty = text.chomp.include?("\n")
        body = pretty ? JSON.pretty_generate(json) : JSON.generate(json)
        text.end_with?("\n") ? "#{body}\n" : body
      end
    end
  end
end
