require 'open3'

module Zsh
  def self.capture(env, dir, command, input: '', flags: %w[-lic])
    Open3.capture3(env, 'zsh', *flags, command, chdir: dir, stdin_data: input)
  end
end
