require_relative '../../../spec_helper'
require 'dude/launch/yolo'

describe Dude::Launch::Yolo, '#run' do
  include RR::DSL

  let(:env) { {} }
  let(:files) { Object.new }
  let(:dirs) { Object.new }
  let(:sh) { double }
  let(:sut) { described_class.new(env, files, dirs, sh) }
  let(:flag) { { 'DUDE_RESTART' => '/t/restart' } }
  let(:agents) { ['claude', 'agents', '--dangerously-skip-permissions'] }
  let(:resume) do
    ['claude', '--dangerously-skip-permissions',
     '-c', 'u have been restarted continue if needed']
  end

  before do
    mock(dirs).mktmpdir('dude') { |&block| block.call('/t') }
    mock(files).join('/t', 'restart') { '/t/restart' }
  end

  it 'runs claude agents with the skip flag' do
    mock(sh).system(anything, *agents) { true }
    mock(files).file?('/t/restart') { false }
    sut.run
  end

  it 'gives claude the flag path in DUDE_RESTART' do
    mock(sh).system(flag, anything, anything, anything) { true }
    mock(files).file?('/t/restart') { false }
    sut.run
  end

  it 'does not set DUDE_RESTART in ENV' do
    mock(sh).system(anything, *agents) { true }
    mock(files).file?('/t/restart') { false }
    sut.run
    expect(env.key?('DUDE_RESTART')).to be false
  end

  it 'runs inside the private folder that mktmpdir removes' do
    mock(sh).system(anything, *agents) { true }
    mock(files).file?('/t/restart') { false }
    sut.run
  end

  it 'resumes while the flag is left by a run' do
    count = 0
    mock(sh).system(anything, *agents) { true }
    mock(files).file?('/t/restart') { (count += 1) == 1 }.times(2)
    mock(files).delete('/t/restart')
    mock(sh).system(anything, *resume) { true }
    sut.run
  end
end

describe Dude::Launch::Yolo, 'defaults' do
  include RR::DSL

  it 'uses the real Dir, File and Kernel by default' do
    mock(Dir).mktmpdir('dude') { |&block| block.call('/t') }
    mock(File).join('/t', 'restart') { '/t/restart' }
    mock(File).file?('/t/restart') { false }
    mock(Kernel).system(anything, 'claude', 'agents', '--dangerously-skip-permissions') { true }
    described_class.new.run
  end
end
