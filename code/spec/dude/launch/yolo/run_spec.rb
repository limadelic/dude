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
  let(:resume) { ['claude', '--dangerously-skip-permissions', '-c', note] }
  let(:sut) do
    described_class.new(env: env, files: files, dirs: dirs, sh: sh)
  end

  before do
    mock(dirs).mktmpdir('dude') { |&block| block.call('/t') }
    mock(files).join('/t', 'restart') { '/t/restart' }
    stub(files).file?('/t/restart') { flags.shift }
  end

  def exit_status
    sut.run
    0
  rescue SystemExit => e
    e.status
  end

  context 'when claude starts' do
    before { mock(sh).system(anything, *agents) { true } }

    it('runs claude agents with the skip flag') do
      expect(exit_status).to eq 0
    end

    it('does not set DUDE_RESTART in ENV') do
      expect { exit_status }.not_to change { env.key?('DUDE_RESTART') }
    end
  end

  context 'when claude gets the flag path' do
    before { mock(sh).system(flag, *agents) { true } }

    it('gives claude the flag path in DUDE_RESTART') do
      expect(exit_status).to eq 0
    end
  end

  context 'when the flag is left by a run' do
    let(:flags) { [true, false] }

    before do
      mock(sh).system(anything, *agents) { true }
      mock(files).delete('/t/restart')
      mock(sh).system(anything, *resume) { true }
    end

    it('resumes with the flag removed') do
      expect { exit_status }.to change { flags.size }.from(2).to(0)
    end
  end
end
