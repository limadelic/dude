module Dude
  module Bin
    GEMSPEC = File.expand_path('../../duder.gemspec', __dir__)

    def self.path = File.expand_path($PROGRAM_NAME)

    def self.version = (Gem.loaded_specs['duder'] || source).version.to_s

    def self.source = Gem::Specification.load(GEMSPEC)
  end
end
