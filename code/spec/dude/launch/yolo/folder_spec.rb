require_relative '../../../spec_helper'
require 'dude/launch/yolo'

describe Dude::Launch::Yolo, 'the private folder' do
  include RR::DSL

  let(:env) { {} }
  let(:files) { Object.new }
  let(:dirs) { Object.new }
  let(:sh) { Object.new }
  let(:flags) { [false] }
  let(:agents) { ['claude', 'agents', '--dangerously-skip-permissions'] }
  let(:continue) { 'u have been restarted continue if needed' }
  let(:resume) { ['claude', '--dangerously-skip-permissions', '-c', continue] }
  let(:sut) { described_class.new(env: env, files: files, dirs: dirs, sh: sh) }
  let(:folder) { {} }

  before do
    mock(dirs).mktmpdir('dude') { |&block| make_folder(&block) }
    mock(files).join('/t', 'restart') { '/t/restart' }
    stub(files).file?('/t/restart') { flags.shift }
  end

  def exit_status
    sut.run
    0
  rescue SystemExit => e
    e.status
  end

  def make_folder(&block)
    folder[:open] = true
    return '/t' unless block

    block.call('/t')
  ensure
    folder[:open] = false if block
  end

  def outcome
    [exit_status, folder[:open]]
  end

  context 'when claude runs inside the private folder' do
    before { mock(sh).system(anything, *agents) { folder[:open] } }

    it('runs claude inside the private folder') do
      expect(exit_status).to eq 0
    end
  end

  context 'when a resumed run runs inside the private folder' do
    let(:flags) { [true, false] }

    before do
      mock(sh).system(anything, *agents) { true }
      mock(files).delete('/t/restart')
      mock(sh).system(anything, *resume) { folder[:open] }
    end

    it('resumes inside the private folder') do
      expect(exit_status).to eq 0
    end
    it('closes the folder') { expect(outcome).to eq [0, false] }
  end

  context 'when claude cannot start inside the private folder' do
    before { mock(sh).system(anything, *agents) { folder[:open] ? nil : true } }

    it('starts claude inside the private folder before it fails') do
      expect(exit_status).to eq 127
    end
    it('closes the folder') { expect(outcome).to eq [127, false] }
  end

  context 'when claude fails' do
    before do
      mock(Dude::Launch::ExitCode).of(anything) { 3 }
      mock(sh).system(anything, *agents) { folder[:open] ? false : true }
    end

    it('removes the private folder when claude fails') do
      expect(outcome).to eq [3, false]
    end
  end
end
