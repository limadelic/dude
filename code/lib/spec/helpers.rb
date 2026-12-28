require 'tempfile'
require 'tmpdir'
require_relative '../dude/clock'
require_relative '../dude/env'
require_relative '../dude/files'
require_relative '../dude/terminal'
require_relative '../dude/helpers/target/move_target'
require_relative '../dude/helpers/usage'
require_relative '../dude/status_line/format'
require_relative '../dude/status_line/status_file'

module Spec
  def self.helpers = Helpers

  module Helpers
    Clock = Dude::Clock
    Env = Dude::Env
    Files = Dude::Files
    Terminal = Dude::Terminal
    Target = Dude::Helpers::Target
    Usage = Dude::Helpers::Usage
    COLORS = Dude::StatusLine::Format::COLORS
    StatusFile = Dude::StatusLine::StatusFile

    def clock = Clock
    def commands = Dude.commands
    def env = Env
    def files = Files
    def filter_of(...) = Dude.filters.filter(...)
    def filters = Dude.filters
    def grammar = Dude.grammar
    def known_class = Dude.dudes.known_class
    def terminal = Terminal
    def move_target(...) = Target.move_target(...)
    def ink_colors = COLORS
    def usage = Usage
    def paint_color = Dude.dudes.color
    def palette = Dude.backgrounds
    def named_type = Dude.filters.named
    def open_names = Spec.open_check.names
    def path_guard = Spec.path.guard
    def claude_class = Dude.dudes.claude
    def status_file = StatusFile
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
