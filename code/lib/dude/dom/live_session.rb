require 'json'
require_relative '../job/state_file'

module Dude
  module Dom
    class LiveSession
      def initialize(id)
        @id = id
      end

      def folders = files.map { |path| read(path)['cwd'] }

      def move(folder)
        changes = { 'cwd' => folder, 'nameSource' => 'user' }
        files.each { |path| Job::StateFile.new(path).merge(changes) }
      end

      private

      def files
        Dir.glob("#{Dir.home}/.claude/sessions/*.json").select do |path|
          read(path)['sessionId'] == @id
        end
      end

      def read(path) = JSON.parse(File.read(path))
    end
  end
end
