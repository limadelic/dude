require_relative '../../terminal'
require_relative '../../claude/account'
require_relative 'account_marks'

module Dude
  module Interface
    class Bar
      class AccountMark
        Account = Claude::Account

        def initialize(show, account: Account.new({}))
          @show = show
          @account = account
        end

        def set(icon)
          email = @account.email
          Terminal.abort('no account is logged in') unless email
          AccountMarks.set(email, icon)
          @show.run(['account'])
        end
      end
    end
  end
end
