module Dude
  class Minion
    module Bash
      class Scripts
        SCRIPT = /
          \b(?:ba|z)?sh\s+(?:-\S+\s+)*-\w*c\w*\s+
          (?:"((?:\\.|[^"\\])*)"|'([^']*)')
        /x

        def self.of(command)
          command.scan(SCRIPT).map { it.compact.first }.join("\n")
        end
      end
    end
  end
end
