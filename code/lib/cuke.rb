ENV.delete('TERMINAL_EMULATOR')

require_relative 'spec/home'
Spec.home.install

require 'simplecov'
require_relative 'spec/path/guard'
SimpleCov.command_name 'cucumber'

Spec.path.guard.install

require 'open3'
require_relative 'dude/helpers/cli'

module Cuke
end
