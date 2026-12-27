require_relative '../../../spec_helper'
require 'dude/launch/yolo'

describe Dude::Launch::Yolo, '#run' do
  include RR::DSL

  let(:env) { {} }
  let(:files) { Object.new }
  let(:dirs) { Object.new }
  let(:sh) { Object.new }
  let(:flags) { [false] }
  let(:flag) { { 'DUDE_RESTART' => '/t/restart' } }
  let(:note) { 'u have been restarted continue if needed' }
  let(:agents) { %w[claude agents --dangerously-skip-permissions] }
  let(:resume) do
    ['claude', '--dangerously-skip-permissions', '-c', note]
  end
  let(:sut) do
    described_class.new(env: env, files: files, dirs: dirs, sh: sh)
  end

  before do
    mock(dirs).mktmpdir('dude') { |&block| block.call('/t') }
    mock(files).join('/t', 'restart') { '/t/restart' }
    stub(files).file?('/t/restart') { flags.shift }
  end

  it 'runs claude agents with the skip flag' do
    mock(sh).system(anything, *agents) { true }
    sut.run
  end

  it 'gives claude the flag path in DUDE_RESTART' do
    mock(sh).system(flag, *agents) { true }
    sut.run
  end

  it 'does not set DUDE_RESTART in ENV' do
    mock(sh).system(anything, *agents) { true }
    sut.run
    expect(env.key?('DUDE_RESTART')).to be false
  end

  describe 'when the flag is left by a run' do
    let(:flags) { [true, false] }

    it 'resumes with the flag removed' do
      mock(sh).system(anything, *agents) { true }
      mock(files).delete('/t/restart')
      mock(sh).system(anything, *resume) { true }
      sut.run
      expect(flags).to be_empty
    end
  end
end

describe Dude::Launch::Yolo, 'defaults' do
  include RR::DSL

  let(:agents) { %w[claude agents --dangerously-skip-permissions] }
  let(:files) { Object.new }
  let(:dirs) { Object.new }
  let(:sh) { Object.new }

  before do
    stub(files).join { '/t/restart' }
    stub(files).file?('/t/restart') { false }
  end

  it 'takes ENV by default' do
    mock(dirs).mktmpdir('dude') { |&block| block.call('/t') }
    mock(ENV)['SSH_CONNECTION'] { '' }
    mock(sh).system(anything, *agents) { true }
    described_class.new(files: files, dirs: dirs, sh: sh).run
  end

  it 'takes Kernel by default' do
    mock(dirs).mktmpdir('dude') { |&block| block.call('/t') }
    mock(Kernel).system(anything, *agents) { true }
    described_class.new(env: {}, files: files, dirs: dirs).run
  end

  it 'takes File by default' do
    mock(dirs).mktmpdir('dude') { |&block| block.call('/t') }
    mock(File).join('/t', 'restart') { '/t/restart' }
    mock(File).file?('/t/restart') { false }
    mock(sh).system(anything, *agents) { true }
    described_class.new(env: {}, dirs: dirs, sh: sh).run
  end

  it 'takes Dir by default' do
    mock(Dir).mktmpdir('dude') { |&block| block.call('/t') }
    mock(sh).system(anything, *agents) { true }
    described_class.new(env: {}, files: files, sh: sh).run
  end
end
