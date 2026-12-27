require_relative '../spec_helper'
require 'dude/uninstall'
require 'tmpdir'
require 'fileutils'

describe Dude::Uninstall do
  include RR::DSL

  let(:sut) { described_class.new(steps, dirs) }
  let(:steps) { Object.new }
  let(:dirs) { Object.new }
  let(:left) { [] }
  let(:fault) { nil }
  let(:folder) { '/f' }
  let(:went) { "dude state went to #{folder}\n" }
  let(:nothing) { "#{went}Nothing of dude stayed.\n" }

  before do
    stub(dirs).mktmpdir('dude_uninstall') { folder }
    stub(steps).run('/f', []) do |_, notes|
      notes.concat(left)
      raise fault if fault
    end
  end

  it 'prints the folder and says nothing stayed' do
    expect { sut.run }.to output(nothing).to_stdout
  end

  context 'when files stay' do
    let(:left) { %w[a b a] }
    let(:stayed) { "#{went}Stayed: a; b; your files and Claude Code\n" }

    it 'names each one time' do
      expect { sut.run }.to output(stayed).to_stdout
    end
  end

  context 'when a part fails' do
    let(:left) { ['a'] }
    let(:fault) { 'boom' }
    let(:rest) { 'the rest (uninstall stopped)' }
    let(:why) { "dude uninstall stopped: boom\n" }
    let(:stayed) { "#{went}Stayed: a; #{rest}; your files and Claude Code\n" }

    before { dont_allow(Dude::Uninstall::Mover).move }

    it 'keeps the notes so far, names the rest and takes no file out' do
      expect { sut.run }.to output(stayed).to_stdout.and output.to_stderr
    end

    it 'says why' do
      expect { sut.run }.to output(why).to_stderr.and output.to_stdout
    end
  end

  describe '.run' do
    before do
      stub(Dir).home { '/u' }
      stub(Dude::Local::Session).home { '/h' }
      stub(Dir).mktmpdir('dude_uninstall') { '/f' }
      stub(Dude::Uninstall::Steps).new('/h', '/u/dom') { steps }
    end

    it 'takes the home of the session and the dom folder' do
      expect { described_class.run }.to output(nothing).to_stdout
    end
  end

  context 'with the real disk' do
    let(:sut) { described_class.new(real, dirs) }
    let(:real) { Dude::Uninstall::Steps.new(@home, @home) }
    let(:folder) { File.join(@home, 'went') }
    let(:state) { { 'dude/bar.json' => '{}', 'status.json' => '{"spent":1}' } }
    let(:own) do
      {
        'skills/mine/SKILL.md' => "# mine\n",
        'agents/mine.md' => "# agent\n",
        'hooks/mine.rb' => "puts 'mine'\n",
        'shell.zshrc' => "export MINE=1\n"
      }
    end

    around do |example|
      Dir.mktmpdir do |dir|
        @home = dir
        example.run
      end
    end

    before do
      own.merge(state).each do |path, text|
        FileUtils.mkdir_p(File.dirname(File.join(@home, path)))
        File.write(File.join(@home, path), text)
      end
      expect { sut.run }.to output(nothing).to_stdout
    end

    it 'keeps the user own files byte for byte' do
      expect(own.keys.to_h { [_1, File.binread("#{@home}/#{_1}")] }).to eq(own)
    end
  end
end
