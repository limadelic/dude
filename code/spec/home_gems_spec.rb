require 'json'
require 'open3'
require 'rbconfig'

RSpec.describe 'the made-up home keeps the gems' do
  def home = File.expand_path('../lib/spec/home', __dir__)

  def bare
    keys = ENV.keys.grep(/\A(BUNDLE|RUBYOPT)/)
    keys.to_h { [_1, nil] }.merge('GEM_HOME' => nil, 'GEM_PATH' => nil)
  end

  def grand = "`#{RbConfig.ruby} -e 'puts Gem.path'`.split(\"\\n\")"

  def script
    "require 'json'; require #{home.inspect}; before = Gem.path; " \
    "Spec::Home.install; after = #{grand}; puts JSON.dump([before, after])"
  end

  def real(path) = File.exist?(path) ? File.realpath(path) : path

  def paths
    out, status = Open3.capture2e(bare, RbConfig.ruby, '-e', script)
    raise out unless status.success?

    JSON.parse(out)
  end

  it 'has the same gem path in a child of the made-up home' do
    before, after = paths
    expect(after.map { real(_1) }.sort).to eq(before.map { real(_1) }.sort)
  end
end
