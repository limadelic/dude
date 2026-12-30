require 'tempfile'
require 'tmpdir'
require_relative '../dude/refusal'
require_relative '../dude/terminal'

module Spec
  module Helpers
    Refusal = Dude::Refusal
    Terminal = Dude::Terminal

    def strip(s)
      s.gsub(/\e\[[0-9;]*m/, '')
    end

    def expect_abort(message, &action)
      mock(Terminal).abort(message.chomp) { raise SystemExit }
      expect { action.call }.to raise_error(SystemExit)
    end

    def must_refuse(message, &action)
      expect { action.call }.to raise_error(Refusal, message.chomp)
    end

    def screen_of
      old = [$stdout, $stderr];
      $stdout = $stderr = StringIO.new; yield; $stdout.string
    ensure
      $stdout, $stderr = old
    end

    RSpec.configure do |config|
      config.include self
    end
  end
end
