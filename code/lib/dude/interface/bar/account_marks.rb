require_relative '../../files'
require_relative '../../env'

module Dude
  module Interface
    class Bar
      class AccountMarks
        def self.file = File.join(Env.claude, 'dude/accounts.json')

        def self.read = Files.data(Files.text(file, encoding: 'UTF-8')) || {}

        def self.key(marks, email)
          marks.keys.find { email.start_with?(_1) }
        end

        def self.merge(marks, email, icon)
          marks.merge((key(marks, email) || email) => icon)
        end

        def self.set(email, icon)
          Files.save(file, merge(read, email, icon))
        end
      end
    end
  end
end
