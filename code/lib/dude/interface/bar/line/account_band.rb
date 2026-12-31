require_relative '../account_marks'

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

            mark(email) || email[/\A[^@]+/]
          end

          private

          def mark(email)
            marks[AccountMarks.key(marks, email)]
          end

          def marks = AccountMarks.read
        end
      end
    end
  end
end
