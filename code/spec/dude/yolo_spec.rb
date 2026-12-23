require_relative '../spec_helper'
require 'dude/yolo'
require 'tmpdir'

describe Dude::Yolo do
  include RR::DSL

  let(:sut) { described_class.new }
  let(:resume) do
    'source ~/.zshrc; claude --dangerously-skip-permissions ' \
      '-c "u have been restarted continue if needed"'
  end

  around do |example|
    Dir.mktmpdir { |dir| Dir.chdir(dir) { example.run } }
  end

  describe '#run' do
    it 'runs claude agents with the skip flag' do
      mock(sut).system(
        'claude', 'agents', '--dangerously-skip-permissions'
      ) { true }
      sut.run
    end

    it 'passes the args after the skip flag' do
      mock(sut).system(
        'claude', 'agents', '--dangerously-skip-permissions', '--model', 'opus'
      ) { true }
      sut.run('--model', 'opus')
    end

    it 'resumes without args when a restart file is there' do
      File.write('restart', '')
      mock(sut).system('zsh', '-c', resume) { true }
      sut.run('--model', 'opus')
      expect(File.exist?('restart')).to be false
    end

    it 'resumes again while a resumed run leaves a restart file' do
      File.write('restart', '')
      mock(sut).system('zsh', '-c', resume) { File.write('restart', '') }
      mock(sut).system('zsh', '-c', resume) { true }
      sut.run
      expect(File.exist?('restart')).to be false
    end
  end
end
