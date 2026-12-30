ENV.delete('TERMINAL_EMULATOR')

require_relative 'spec/home'
Spec::Home.install

require 'simplecov'
require_relative 'spec/path/guard'
SimpleCov.command_name 'cucumber'

Spec::Path::Guard.install

require 'open3'
require_relative 'dude/interface/cli'

module Cuke
end
