require 'etc'
require 'open3'

RSpec.describe 'the run home' do
  it 'is a made-up home, not the real one' do
    expect(Dir.home).not_to eq(Etc.getpwuid.dir)
  end

  it 'is the folder the helper made' do
    expect(Dir.home).to eq(Spec::Home.dir)
  end

  it 'is the same home for a child process' do
    out, = Open3.capture2('sh', '-c', 'printf %s "$HOME"')
    expect(out).to eq(Dir.home)
  end

  it 'takes ZDOTDIR out of the environment' do
    helper = File.expand_path('../lib/spec/home', __dir__)
    code = 'require ARGV[0]; Spec::Home.install; '
    code += 'print ENV["ZDOTDIR"].inspect'
    env = { 'ZDOTDIR' => 'made-up' }
    out, = Open3.capture2(env, RbConfig.ruby, '-e', code, helper)
    expect(out).to eq('nil')
  end
end
