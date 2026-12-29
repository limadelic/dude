require 'tempfile'
require 'tmpdir'
require_relative '../dude/clock'
require_relative '../dude/env'
require_relative '../dude/files'
require_relative '../dude/refusal'
require_relative '../dude/terminal'
require_relative '../dude/helpers/target/move_target'
require_relative '../dude/helpers/usage'
require_relative '../dude/dudes/claude'
require_relative '../dude/dudes/paint'
require_relative '../dude/status_line/format'
require_relative '../dude/status_line/status_file'

module Spec
  def self.helpers = Helpers

  module Helpers
    Clock = Dude::Clock
    COLOR = Dude::Dudes::Paint::COLOR
    Claude = Dude::Dudes::Claude
    Dudes = Dude::Dudes
    Commands = Dude::Commands
    Filters = Dude::Filters
    Filter = Dude::Filters::Filter
    NAMED = Dude::Filters::NAMED
    Env = Dude::Env
    Files = Dude::Files
    Refusal = Dude::Refusal
    Terminal = Dude::Terminal
    Target = Dude::Helpers::Target
    MoveTarget = Dude::Helpers::Target::MoveTarget
    Usage = Dude::Helpers::Usage
    COLORS = Dude::StatusLine::Format::COLORS
    StatusFile = Dude::StatusLine::StatusFile

    def clock = Clock
    def commands = Commands
    def env = Env
    def files = Files
    def filter_of(...) = Filter.new(...)
    def filters = Filters
    def grammar = Dude.grammar
    def terminal = Terminal
    def move_target(...) = MoveTarget.new(...)
    def ink_colors = COLORS
    def usage = Usage
    def paint_color = COLOR
    def named_type = NAMED
    def open_names = Spec.open_check.names
    def path_guard = Spec.path.guard
    def claude_class = Claude
    def status_file = StatusFile
    def dudes_module = Dudes

    def strip(s)
      s.gsub(/\e\[[0-9;]*m/, '')
    end

    def expect_abort(message, &action)
      mock(terminal).abort(message.chomp) { raise SystemExit }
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
  end
end

RSpec.configure do |config|
  config.include Spec.helpers
end
