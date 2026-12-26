require 'json'

module Dude
  module Guide
    class FolderMode
      FILES = %w[settings.local.json settings.json]

      def initialize(folder)
        @folder = folder
      end

      def mode
        FILES.each do |file|
          found = mode_in(File.join(@folder, '.claude', file))
          return found if found
        end
        nil
      end

      private

      def mode_in(path)
        data = data_of(path)
        return unless data
        return :unknown unless data.is_a?(Hash)
        return unless data.key?('permissions')

        text(data['permissions'])
      end

      def data_of(path)
        JSON.load_file(path) if File.file?(path)
      rescue JSON::ParserError, SystemCallError
        :unknown
      end

      def text(perms)
        return :unknown unless perms.is_a?(Hash)
        return unless perms.key?('defaultMode')

        mode = perms['defaultMode']
        mode.is_a?(String) ? mode : :unknown
      end
    end
  end
end
