require 'open3'

module Spec
  module OpenCheck
    NAMES = %w[open xdg-open]
    SHELL = 'command -v open xdg-open'

    def self.run(bin, env, flags)
      found = paths(env, flags)
      NAMES.zip(found).each { |name, path| check(bin, name, path) }
    end

    def self.paths(env, flags)
      out, = Open3.capture2(env, 'zsh', *flags, SHELL)
      out.lines(chomp: true)
    end

    def self.check(bin, name, path)
      want = File.join(bin, name)
      return if path == want

      raise "path guard: zsh runs #{name} from #{path || 'nothing'}, " \
            "not #{want}"
    end
  end
end
