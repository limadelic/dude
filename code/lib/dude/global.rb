require_relative 'local/session'
require_relative 'document'

module Dude
  class Global
    FILE = 'CLAUDE.md'

    def run(words)
      path = File.join(Local::Session.home, FILE)
      missing = 'no global CLAUDE.md'
      unreadable = 'cannot read the global CLAUDE.md'
      Document.new(path, missing, unreadable).run(words)
    end
  end
end
