require_relative '../../../env'
require_relative '../../../files'

module Dude
  module Interface
    class Bar
      module Line
        class AccountBand
          def initialize(account)
            @account = account
          end

          def call
            email = @account.email
            return nil unless email

            marks.find { |prefix, _| email.start_with?(prefix) }&.last
          end

          private

          def marks
            path = File.join(Env.claude, 'dude/accounts.json')
            Files.data(Files.text(path, encoding: 'UTF-8')) || {}
          end
        end
      end
    end
  end
end
