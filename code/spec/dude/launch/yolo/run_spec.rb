require_relative '../../../spec_helper'
require 'dude/launch/yolo'

describe Dude::Launch::Yolo, '#run' do
  include RR::DSL

  let(:env) { {} }
  let(:files) { Object.new }
  let(:dirs) { Object.new }
  let(:sh) { Object.new }
  let(:flag) { { 'DUDE_RESTART' => '/t/restart' } }
  let(:note) { 'u have been restarted continue if needed' }
  let(:agents) { %w[claude agents --dangerously-skip-permissions] }
  let(:resume) { ['claude', '--dangerously-skip-permissions', '-c', note] }
  let(:sut) do
    described_class.new(env: env, files: files, dirs: dirs, sh: sh)
  end

  before do
    mock(dirs).mktmpdir('dude') { |&block| block ? block.call('/t') : '/t' }
    mock(files).join('/t', 'restart') { '/t/restart' }
  end

  def exit_status
    sut.run
    0
  rescue SystemExit => e
    e.status
  end

  context 'when claude starts' do
    before do
      mock(sh).system(flag, *agents) { true }
      mock(files).file?('/t/restart') { false }
    end

    it('runs claude agents with the skip flag') do
      expect(exit_status).to eq 0
    end

    it('does not set DUDE_RESTART in ENV') do
      expect { exit_status }.not_to change { env.key?('DUDE_RESTART') }
    end

    it('gives claude the flag path in DUDE_RESTART') do
      expect(exit_status).to eq 0
    end

    context 'when a restart file is in the current folder' do
      before do
        dont_allow(files).file?('restart')
        dont_allow(files).delete('restart')
      end

      it('leaves a restart file in the current folder alone') do
        expect(exit_status).to eq 0
      end
    end
  end

  context 'when the flag is left by a run' do
    before do
      mock(sh).system(flag, *agents) { true }.ordered
      mock(files).file?('/t/restart') { true }.ordered
      mock(files).delete('/t/restart').once.ordered
      mock(sh).system(flag, *resume) { true }.ordered
      mock(files).file?('/t/restart') { false }.ordered
    end

    it('resumes with the flag removed') do
      expect(exit_status).to eq 0
    end
  end
end
