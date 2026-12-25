require 'fileutils'
require 'json'
require_relative '../settings_file'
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
        return ["#{PATH} (a link, not a file)"] if File.symlink?(@path)

        data = read
        return [PATH] if gone.empty? || data.nil? || @git.tracked?(@path)

        emptied?(gone, data) ? moved : cut(gone, data)
      end

      private

      def emptied?(gone, data)
        data.fetch('silos', {}).keys.all? { gone.include?(_1) } &&
          other_empty?(data)
      end

      def other_empty?(data)
        data.except('silos').values.all? { empty_list?(_1) }
      end

      def empty_list?(value)
        (value.is_a?(Array) || value.is_a?(Hash)) && value.empty?
      end

      def moved
        return [] if Mover.move(@path, File.join(@folder, PATH))

        ["#{PATH} (cannot move)"]
      end

      def cut(gone, data)
        return ["#{PATH} (cannot copy)"] unless copy

        store(data.merge('silos' => data['silos'].except(*gone)))
      rescue SystemCallError
        ["#{PATH} (cannot write)"]
      end

      def store(data)
        SettingsFile.new(@path).write(data)
        []
      end

      def copy
        FileUtils.mkdir_p(File.dirname(copy_path))
        FileUtils.cp(@path, copy_path)
        true
      rescue SystemCallError
        false
      end

      def copy_path = File.join(@folder, PATH)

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
