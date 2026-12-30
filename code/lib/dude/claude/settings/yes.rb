require_relative 'settings_file'
require_relative '../../env'

module Dude
  module Claude
    module Settings
      class Yes
        KEY = 'skipDangerousModePermissionPrompt'.freeze
        FILE = 'settings.json'.freeze

        def initialize(file: SettingsFile.new(File.join(Env.claude, FILE)))
          @file = file
        end

        def yes? = @file.read&.dig(KEY) == true
      end
    end
  end
end
