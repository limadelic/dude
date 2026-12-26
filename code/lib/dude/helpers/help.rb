require_relative 'whole_shell'

module Dude
  module Helpers
    module Help
      def help(shell, subcommand = false)
        super(WholeShell.new(shell), subcommand)
      end

      def namespace(*) = super.delete_suffix('_command')
    end
  end
end
