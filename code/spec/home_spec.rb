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
end
