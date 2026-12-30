require 'simplecov'
require_relative 'dude/env'
Dude::Env.delete('TERMINAL_EMULATOR')

require_relative '../features/support/guards/home'
require_relative '../features/support/guards/path/guard'

module Cuke
  Home = Spec::Home
  Guard = Spec::Path::Guard

  Home.install

  SimpleCov.command_name 'cucumber'

  Guard.install

  require 'open3'
  require_relative 'dude/interface/cli'
end
