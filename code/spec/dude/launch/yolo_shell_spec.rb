require_relative '../../spec_helper'
require 'dude/launch/yolo_shell'
require 'tmpdir'

describe Dude::Launch::YoloShell do
  let(:line) { 'claude --dangerously-skip-permissions -c "go on"' }
  let(:direct) { ['claude', '--dangerously-skip-permissions', '-c', 'go on'] }

  around do |example|
    Dir.mktmpdir { |dir| Dir.chdir(dir) { example.run } }
  end

  def fake(name)
    File.write(name, '')
    File.chmod(0o755, name)
    File.expand_path(name)
  end

  def argv_for(env)
    described_class.new(env).argv(line)
  end

  it 'sources the zshrc in zsh, the same call as before' do
    env = { 'SHELL' => fake('zsh'), 'PATH' => Dir.pwd }
    expect(argv_for(env)).to eq [
      'zsh', '-c', "source ~/.zshrc; #{line}"
    ]
  end

  it 'calls zsh by its name' do
    env = { 'SHELL' => fake('zsh'), 'PATH' => Dir.pwd }
    expect(argv_for(env).first).to eq 'zsh'
  end

  it 'sources the bashrc in bash' do
    env = { 'SHELL' => fake('bash'), 'PATH' => Dir.pwd }
    expect(argv_for(env)).to eq [
      'bash', '-c', "source ~/.bashrc; #{line}"
    ]
  end

  it 'starts claude directly in fish' do
    env = { 'SHELL' => fake('fish'), 'PATH' => Dir.pwd }
    expect(argv_for(env)).to eq direct
  end

  it 'starts claude directly when SHELL is not on the machine' do
    env = { 'SHELL' => File.join(Dir.pwd, 'zsh'), 'PATH' => Dir.pwd }
    expect(argv_for(env)).to eq direct
  end

  it 'starts claude directly when SHELL is a folder, not a file' do
    Dir.mkdir('zsh')
    env = { 'SHELL' => File.expand_path('zsh'), 'PATH' => Dir.pwd }
    expect(argv_for(env)).to eq direct
  end

  it 'starts claude directly when SHELL is not executable' do
    File.write('zsh', '')
    Dir.mkdir('bin')
    fake('bin/zsh')
    bin = File.expand_path('bin')
    env = { 'SHELL' => File.expand_path('zsh'), 'PATH' => bin }
    expect(argv_for(env)).to eq direct
  end

  it 'starts claude directly when zsh on PATH is not executable' do
    fake('zsh')
    Dir.mkdir('bin')
    File.write('bin/zsh', '')
    bin = File.expand_path('bin')
    env = { 'SHELL' => File.expand_path('zsh'), 'PATH' => bin }
    expect(argv_for(env)).to eq direct
  end

  it 'starts claude directly when SHELL is empty' do
    expect(argv_for({ 'SHELL' => '', 'PATH' => Dir.pwd })).to eq direct
  end

  it 'starts claude directly when SHELL is not set' do
    expect(argv_for({ 'PATH' => Dir.pwd })).to eq direct
  end

  it 'starts claude directly when PATH is not set' do
    expect(argv_for({ 'SHELL' => fake('zsh') })).to eq direct
  end

  it 'starts claude directly when zsh is not in PATH' do
    env = { 'SHELL' => fake('zsh'), 'PATH' => '/nonexistent/dude' }
    expect(argv_for(env)).to eq direct
  end
end
