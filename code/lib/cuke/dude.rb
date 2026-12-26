require 'open3'
require_relative 'paths'

module Cuke
  module Dude
    def dude(*args, stdin: nil, chdir: nil)
      cmd = "#{Paths::DUDE_BIN} #{args.join(' ')}"
      opts = { stdin_data: stdin.to_s, chdir: chdir }.compact
      capture_dude_output({ 'RUBYLIB' => Paths::DUDE_LIB }, cmd, opts)
    end

    private

    def capture_dude_output(env, cmd, opts)
      output, _, status = Open3.capture3(env, cmd, **opts)
      status.success? ? output : raise("CLI failed: #{cmd}")
    end
  end
end
