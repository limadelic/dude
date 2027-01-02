require 'coverage'
require 'securerandom'

module Cover
  ROOT = File.expand_path('../..', __dir__)
  LIB = File.join(ROOT, 'lib')
  GEMS = File.join(ROOT, 'tmp', 'gems')
  GEM = %r{\A.*/gems/duder-[^/]+/lib/}
  GEM_NAMES = %w[simplecov simplecov-html docile simplecov_json_formatter]

  def self.env
    return {} unless ENV.key?('COVERAGE')

    {
      'GEM_PATH' => [GEMS, ScreenText.gem_path, gem_home].join(':'),
      'PATH' => [File.join(GEMS, 'bin'), ENV.fetch('PATH')].join(':'),
      'RUBYOPT' => "-r#{File.expand_path(__FILE__)}"
    }
  end

  def self.gem_home
    GEM_NAMES.filter_map { Gem.loaded_specs[_1]&.base_dir }.uniq.join(':')
  end

  def self.start
    require 'simplecov'
    SimpleCov.print_error_status = false
    Coverage.singleton_class.prepend(Result)
    setup
    SimpleCov.start
  end

  def self.setup
    SimpleCov.root(ROOT)
    SimpleCov.coverage_dir("coverage/parts/#{SecureRandom.hex(8)}")
    SimpleCov.command_name(name)
    SimpleCov.enable_coverage :branch
    SimpleCov.formatters = []
  end

  def self.name
    "dude-#{File.basename($PROGRAM_NAME)}-#{SecureRandom.hex(8)}"
  end

  module Result
    def result(**)
      super.transform_keys { |path| path.sub(GEM, "#{LIB}/") }
    end
  end
end

Cover.start if ENV.key?('COVERAGE')
