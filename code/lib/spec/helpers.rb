require 'tempfile'
require 'tmpdir'

module Spec
  def self.helpers = Helpers

  module Helpers
    def clock = Dude.clock
    def commands = Dude.commands
    def env = Dude.env
    def files = Dude.files
    def filter_of(...) = Dude.filters.filter(...)
    def filters = Dude.filters
    def grammar = Dude.grammar
    def known_class = Dude.dudes.known_class
    def terminal = Dude.terminal
    def move_target(...) = Dude.target.move_target(...)
    def ink_colors = Dude.status_line.style.colors
    def usage = Dude.usage
    def paint_color = Dude.dudes.color
    def palette = Dude.backgrounds
    def named_type = Dude.filters.named
    def open_names = Spec.open_check.names
    def path_guard = Spec.path.guard
    def claude_class = Dude.dudes.claude
    def status_file = Dude.status_line.status_file
    def dudes_module = Dude.dudes

    def strip(s)
      s.gsub(/\e\[[0-9;]*m/, '')
    end

    def expect_abort(message, &action)
      mock(terminal).abort(message.chomp) { raise SystemExit }
      expect { action.call }.to raise_error(SystemExit)
    end

    def must_refuse(message, &action)
      expect { action.call }.to raise_error(Dude.refusal, message.chomp)
    end

    def screen_of
      old = [$stdout, $stderr];
      $stdout = $stderr = StringIO.new; yield; $stdout.string
    ensure
      $stdout, $stderr = old
    end
  end
end

RSpec.configure do |config|
  config.include Spec.helpers
end
