require_relative 'claude'
require_relative 'parked'

module Dude
  module Silo
    class Unpark
      def initialize(name, parked = Parked.new)
        @name = name
        @parked = parked
      end

      def call
        row = @parked.read[@name]
        return unless row

        Claude.run(
          '--bg', '--name', @name, '--resume', row['id'],
          *row.fetch('flags', []), chdir: row['cwd']
        )
        @parked.delete(@name)
        true
      end
    end
  end
end
