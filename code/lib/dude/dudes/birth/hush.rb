require_relative '../../shell'

module Dude
  module Dudes
    module Birth
      module Hush
        SIGNALS = %w[HUP TERM INT]

        def self.run
          old = {}
          SIGNALS.each { old[_1] = set(_1) }
          yield
        ensure
          old.each { Shell.trap(_1, _2) }
        end

        def self.each(items)
          error = items.map { |item| attempt { yield item } }.compact.first
          raise error if error
        end

        def self.attempt
          yield
          nil
        rescue StandardError => e
          e
        end

        def self.set(sig)
          old = Shell.trap(sig) { fire(sig) }
          Shell.trap(sig, 'IGNORE') if old == 'IGNORE'
          old
        end

        def self.quiet = SIGNALS.each { Shell.trap(_1) {} }

        def self.fire(sig)
          quiet
          raise(sig == 'INT' ? Interrupt : SignalException, sig)
        end
      end
    end
  end
end
