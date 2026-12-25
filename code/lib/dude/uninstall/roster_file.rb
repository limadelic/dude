require 'json'
require_relative 'git_check'
require_relative 'mover'

module Dude
  class Uninstall
    class RosterFile
      PATH = 'dude/roster.json'.freeze

      def initialize(home, folder)
        @path = File.join(home, PATH)
        @folder = folder
        @git = GitCheck.new
      end

      def rows
        silos = read&.fetch('silos', {})
        silos if silos.is_a?(Hash)
      end

      def run(gone)
        return [] unless File.exist?(@path)
        return [PATH] unless emptied?(gone)

        return [] if Mover.move(@path, File.join(@folder, PATH))

        ["#{PATH} (cannot move)"]
      end

      private

      def emptied?(gone)
        data = read
        return false unless gone.any? && data && !@git.tracked?(@path)

        data.fetch('silos', {}).keys.all? { gone.include?(_1) } &&
          other_empty?(data)
      end

      def other_empty?(data)
        data.except('silos').values.all? { empty_list?(_1) }
      end

      def empty_list?(value)
        (value.is_a?(Array) || value.is_a?(Hash)) && value.empty?
      end

      def read
        return {} unless File.exist?(@path)

        data = JSON.load_file(@path)
        data if data.is_a?(Hash)
      rescue JSON::ParserError, SystemCallError
        nil
      end
    end
  end
end
