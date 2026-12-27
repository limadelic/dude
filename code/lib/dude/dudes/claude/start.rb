module Dude
  module Dudes
    class Claude
      class Start
        def initialize(call = Call.new, ask = Ask)
          @call = call
          @ask = ask
        end

        def run(*arguments, chdir: '.')
          @call.run(*arguments, chdir: chdir)
        rescue Failed => e
          raise unless refused?(e) && @ask.terminal?

          @ask.new(arguments, chdir, e.message).call
        end

        private

        def refused?(error) = error.all.include?('not trusted')
      end
    end
  end
end
