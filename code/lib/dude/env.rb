require 'forwardable'

module Dude
  module Env
    extend SingleForwardable

    GEMSPEC = File.expand_path('../../duder.gemspec', __dir__)

    def_delegators :ENV, :[], :[]=, :delete, :fetch, :key?

    def self.home = Dir.home

    def self.here = Dir.pwd

    def self.claude = "#{home}/.claude"

    def self.forks = File.join(claude, 'dude', 'forks')

    def self.rug = File.join(claude, 'dude', 'rug.json')

    def self.session = ENV['CLAUDE_CODE_SESSION_ID']

    def self.bin = File.expand_path($PROGRAM_NAME)

    def self.expand(path, base = nil) = File.expand_path(path, base)

    def self.home_in(path)
      path.sub(/\A~(?=\/|\z)/, home).gsub(/\$(?:\{HOME\}|HOME)/, home)
    end

    def self.tilde(text)
      home = Regexp.escape(Env.home)
      text.gsub(%r{(?:\e\[[\d;]*m|(?<![\w.~/-]))\K#{home}(?=/|\z)}, '~')
    end
  end
end
