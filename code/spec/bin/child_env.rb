module ChildEnv
  def bundler_off
    ENV.keys.grep(/\A(BUNDLE|RUBYOPT|RUBYLIB)/).to_h { [_1, nil] }
  end

  def eli_lib = Gem.loaded_specs.fetch('elint').full_require_paths.join(':')
end
