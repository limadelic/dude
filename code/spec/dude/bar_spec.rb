require_relative '../spec_helper'
require 'dude/bar'
require 'tmpdir'

describe Dude::Bar do
  around do |example|
    Dir.mktmpdir do |dir|
      @dir = File.realpath(dir)
      example.run
    end
  end

  let(:bin) { '/opt/tools/dude' }
  let(:command) { '/opt/tools/dude status_line' }
  let(:path) { File.join(@dir, 'settings.json') }
  let(:sut) { described_class.new(bin: bin, path: path) }
  let(:ours) { { 'type' => 'command', 'command' => command, 'padding' => 0 } }

  def settings(data)
    File.write(path, JSON.generate(data))
  end

  def read_settings
    JSON.parse(File.read(path))
  end

  it 'prints usage and exits 1 for any words but on' do
    expect { sut.run(['off']) }.to raise_error(SystemExit, 'Usage: dude bar on')
  end

  it 'prints usage and exits 1 for no words' do
    expect { sut.run([]) }.to raise_error(SystemExit, 'Usage: dude bar on')
  end

  context 'with no settings file' do
    it 'makes one with only the status line' do
      expect { sut.run(['on']) }.to output("bar is on\n").to_stdout
      expect(read_settings).to eq('statusLine' => ours)
    end
  end

  context 'with no status line' do
    before { settings('theme' => 'dark', 'env' => { 'A' => '1' }) }

    it 'adds the status line at the end' do
      expect { sut.run(['on']) }.to output("bar is on\n").to_stdout
      expect(read_settings).to eq(
        'theme' => 'dark', 'env' => { 'A' => '1' }, 'statusLine' => ours
      )
    end
  end

  context 'with our status line at another path' do
    before do
      settings(
        'statusLine' => {
          'type' => 'command', 'command' => '/old/dude status_line',
          'padding' => 2, 'refreshInterval' => 5
        },
        'theme' => 'dark'
      )
    end

    it 'replaces only the command and keeps the other keys in order' do
      expect { sut.run(['on']) }.to output("bar is on\n").to_stdout
      expect(read_settings).to eq(
        'statusLine' => {
          'type' => 'command', 'command' => command,
          'padding' => 2, 'refreshInterval' => 5
        },
        'theme' => 'dark'
      )
    end
  end

  context 'with a command that has words before our path' do
    before do
      settings(
        'statusLine' => {
          'type' => 'command', 'command' => 'x /old/dude status_line'
        }
      )
    end

    it 'counts it as ours' do
      expect { sut.run(['on']) }.to output("bar is on\n").to_stdout
      expect(read_settings['statusLine']['command']).to eq(command)
    end
  end

  context 'with our status line at the same path' do
    before { settings('statusLine' => ours) }

    it 'changes nothing' do
      expect { sut.run(['on']) }.to output("bar is on already\n").to_stdout
      expect(read_settings).to eq('statusLine' => ours)
    end
  end

  context 'with another status line' do
    let(:other) do
      { 'type' => 'command', 'command' => '/usr/bin/tool status_line' }
    end

    before { settings('statusLine' => other) }

    it 'changes nothing and exits 1' do
      expect { sut.run(['on']) }
        .to raise_error(SystemExit, 'another status line is there')
      expect(read_settings).to eq('statusLine' => other)
    end
  end

  context 'with a file that is not valid JSON' do
    before { File.write(path, '{ "theme": ') }

    it 'changes nothing and exits 1' do
      expect { sut.run(['on']) }
        .to raise_error(SystemExit, 'settings.json is not valid JSON')
      expect(File.read(path)).to eq('{ "theme": ')
    end
  end

  context 'with a file that is not an object' do
    before { File.write(path, '[1, 2]') }

    it 'changes nothing and exits 1' do
      expect { sut.run(['on']) }
        .to raise_error(SystemExit, 'settings.json is not valid JSON')
      expect(File.read(path)).to eq('[1, 2]')
    end
  end
end
