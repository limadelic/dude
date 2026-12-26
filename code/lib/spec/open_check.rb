require 'open3'

module Spec
  module OpenCheck
    NAMES = %w[open xdg-open]
    SHELL = 'command -v open xdg-open'

    def self.run(bin, env)
      found = paths(env)
      NAMES.zip(found).each { |name, path| check(bin, name, path) }
    end

    def self.paths(env)
      out, = Open3.capture2(env, 'zsh', '-lic', SHELL)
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
