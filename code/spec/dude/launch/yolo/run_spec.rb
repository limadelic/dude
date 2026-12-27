require_relative '../../../spec_helper'
require 'dude/launch/yolo'

describe Dude::Launch::Yolo, '#run' do
  include RR::DSL

  let(:env) { {} }
  let(:files) { Object.new }
  let(:dirs) { Object.new }
  let(:sh) { double }
  let(:sut) { described_class.new(env, files, dirs, sh) }
  let(:restart) { '/t/restart' }
  let(:flag) { { 'DUDE_RESTART' => restart } }
  let(:agents) { ['claude', 'agents', '--dangerously-skip-permissions'] }
  let(:resume) { ['claude', '--dangerously-skip-permissions', '-c', 'u have been restarted continue if needed'] }

  before do
    mock(dirs).mktmpdir('dude') { |&block| block.call('/t') }
    mock(files).join('/t', 'restart') { restart }
  end

  it('runs claude agents with the skip flag') { mock(sh).system(flag, *agents) { true }; mock(files).file?(restart) { false }; sut.run }
  it('gives claude the flag path in DUDE_RESTART') { mock(sh).system(flag, *agents) { true }; mock(files).file?(restart) { false }; sut.run }
  it('does not set DUDE_RESTART in ENV') { mock(sh).system(anything, *agents) { true }; mock(files).file?(restart) { false }; sut.run; expect(env.key?('DUDE_RESTART')).to be false }
  it('removes the private folder after the run') { mock(sh).system(anything, *agents) { true }; mock(files).file?(restart) { false }; sut.run }
  it('leaves a restart file in the current folder alone') { mock(sh).system(anything, *agents) { true }; mock(files).file?(restart) { false }; sut.run }
  it('resumes without args when the flag is left by the first run') { mock(sh).system(flag, *agents) { true }; count = 0; mock(files).file?(restart) { (count += 1) == 1 }.times(2); mock(files).delete(restart); mock(sh).system(flag, *resume) { true }; sut.run }
end

describe Dude::Launch::Yolo, 'defaults' do
  include RR::DSL

  it('uses the real Dir, File and Kernel by default') { mock(Dir).mktmpdir('dude') { |&block| block.call('/t') }; mock(File).join('/t', 'restart') { '/t/restart' }; mock(File).file?('/t/restart') { false }; mock(Kernel).system(anything, 'claude', 'agents', '--dangerously-skip-permissions') { true }; described_class.new.run }
end
