require 'simplecov'
require_relative 'dude/env'

require_relative '../features/support/guards/home'
require_relative '../features/support/guards/path/guard'

module Cuke
  Env = Dude::Env
  Home = Spec::Home
  Guard = Spec::Path::Guard

  Env.delete('TERMINAL_EMULATOR')

  Home.install

  SimpleCov.command_name 'cucumber'

  Guard.install

  require 'open3'
  require_relative 'dude/interface/cli'
end
