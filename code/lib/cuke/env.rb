ENV.delete('TERMINAL_EMULATOR')

require_relative '../spec/home'
Spec::Home.install

require 'simplecov'
require_relative '../spec/path_guard'
SimpleCov.command_name 'cucumber'

Spec::PathGuard.install

require 'open3'
require_relative 'activity_server'
require_relative 'dude'
require_relative 'status_line_result'
require_relative '../dude/helpers/cli'

module Cuke
  class Env
  end
end

Cuke::ActivityServer.start

at_exit do
  Cuke::ActivityServer.stop
end
