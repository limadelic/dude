require_relative '../../../env'
require_relative '../../../helpers/json'

module Dude
  module Interface
    class Bar
      module Line
        class AccountBand
          include Helpers
          include Json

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
            read_json(File.join(Env.claude, 'dude/accounts.json')) || {}
          end
        end
      end
    end
  end
end
