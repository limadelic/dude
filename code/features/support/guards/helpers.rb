require 'tempfile'
require 'tmpdir'
require_relative '../../../lib/dude/refusal'
require_relative '../../../lib/dude/terminal'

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
      out = StringIO.new
      Terminal.swap(out, out) { yield }
      out.string
    end

    RSpec.configure do |config|
      config.include self
    end
  end
end
