module Spec
  module Helpers
    def strip(s)
      s.gsub(/\e\[[0-9;]*m/, '')
    end

    def expect_abort(message, &action)
      expect do
        expect { action.call }.to raise_error(SystemExit) do |error|
          expect(error.status).to eq(1)
        end
      end.to output(message).to_stderr
    end

    def expect_refusal(message, &action)
      expect { action.call }.to raise_error(Dude::Refusal, message.chomp)
    end

    def capture_output
      old = [$stdout, $stderr];
      $stdout = $stderr = StringIO.new; yield; $stdout.string
    ensure
      $stdout, $stderr = old
    end
  end
end

RSpec.configure do |config|
  config.include Spec::Helpers
end
