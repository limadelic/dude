require_relative '../../../claude/cli'
require_relative '../../roster/listener'
require_relative 'look'
require_relative 'row'
require_relative '../../../terminal'
require_relative 'session'
require_relative '../hush'
require_relative 'undo'
require_relative '../../parentage'

module Dude
  module Dudes
    module Birth
      module Forks
        class Creation
          MARK = Parentage::MARK
          Hush = Birth::Hush
          Missing = Claude::Failure::Missing
          Listener = Dudes::Roster::Listener

          def self.of(dude, suffix, registry)
            name = "#{dude.name}#{MARK}#{suffix}"
            row = Row.new(name, dude, suffix)
            local = Listener.for(:fork).new(name)
            session = Session.new(name, dude, registry)
            new(name, row, local, session, Look.new(dude))
          end

          def initialize(name, row, local, session, look)
            @name = name
            @row = row
            @local = local
            @session = session
            @look = look
          end

          def call
            Hush.run { finish(Undo.new(@row, @local, @session).call { make }) }
          end

          private

          def make
            @row.hold
            @local.make
            settle(@session.start)
            Terminal.puts "made: #{@name}"
          end

          def settle(id)
            @row.seat(id)
            @session.wait(id)
            @look.call(id)
          end

          def finish(error)
            return true unless error
            raise error if error.is_a?(Missing)

            Terminal.warn failed(error)
            error.is_a?(SignalException) ? Terminal.exit(1) : false
          end

          def failed(error)
            return 'interrupted' if error.is_a?(SignalException)

            "#{@name}: #{error.message}"
          end
        end
      end
    end
  end
end
