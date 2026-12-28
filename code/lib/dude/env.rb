require 'forwardable'

module Dude
  def self.env = Env

  module Env
    extend SingleForwardable

    GEMSPEC = File.expand_path('../../duder.gemspec', __dir__)

    def_delegators :ENV, :[], :[]=, :fetch, :key?

    def self.home = Dir.home

    def self.here = Dir.pwd

    def self.gems = Gem.bindir

    def self.claude = "#{home}/.claude"

    def self.session = ENV['CLAUDE_CODE_SESSION_ID']

    def self.bin = File.expand_path($PROGRAM_NAME)

    def self.version = (Gem.loaded_specs['duder'] || source).version.to_s

    def self.source = Gem::Specification.load(GEMSPEC)
  end
end
