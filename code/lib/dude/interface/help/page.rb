require_relative 'whole_shell'

module Dude
  module Interface
    module Help
      module Page
        def help(shell, subcommand = false)
          super(WholeShell.new(shell), subcommand)
        end

        def namespace(*) = super.delete_suffix('_command')
      end
    end
  end
end
