module Dude
  module Guide
    module Ask
      WORDS = {
        '--dangerously-skip-permissions' =>
          'This starts Claude on your machine with no permission prompts: ' \
          'it changes files and runs commands without asking you. y/n'
      }

      def self.starts(flag) = WORDS.fetch(flag)
    end
  end
end
