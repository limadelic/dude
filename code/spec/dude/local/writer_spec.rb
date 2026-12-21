require 'stringio'
require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/writer'

describe Dude::Local::Writer do
  include RR::DSL

  let(:sut) { described_class.new(input, merge, block) }
  let(:input) { { 'session_id' => 'sid' } }
  let(:merge) { Object.new }
  let(:block) { Object.new }
  let(:rows) { ['Jan 6 9:00 AM sale at nune', 'Jan 7 10:30 AM tide at noon'] }
  let(:path) { '/zorb/dev/CLAUDE.local.md' }
  let(:home) { '/zorb/home' }
  let(:argv) { %w[env claude -p --agent kent --model haiku] }
  let(:minion) { Object.new }
  let(:agents) { Object.new }
  let(:row) { { 'name' => 'kent', 'cwd' => home } }
  let(:pid) { 4321 }
  let(:file) { StringIO.new }
  let(:spawned) { [] }
  let(:order) do
    [
      described_class::ORDER, *rows, "Local: #{path}",
      "Run `eli --rules local` to read the rules. Write the local. " \
      "Then run `eli --profile local #{path}` until it exits 0."
    ].join("\n")
  end

  before do
    stub(merge).rows { rows }
    stub(block).path { path }
    stub(block).writable? { true }
    stub(Tempfile).create('local') { |&run| run.call(file) }
    stub(Dude::Local::Agents).new { agents }
    stub(agents).by_session('sid') { row }
    stub(Dude::Local::Minion).new { minion }
    stub(minion).command { argv }
    stub(minion).home { home }
    stub(Process).detach
    stub(Process).spawn do |*args, **opts|
      spawned << [args, opts]
      pid
    end
  end

  describe '#call' do
    it 'spawns the minion with the claude command line' do
      sut.call
      expect(spawned.first.first).to eq(argv)
    end

    it 'spawns the minion in the silo home, with no output' do
      sut.call
      expect(spawned.first.last).to include(
        chdir: home, out: File::NULL, err: File::NULL
      )
    end

    it 'gives the minion the order, the rows and the local to write' do
      sut.call
      expect(file.string).to eq(order)
    end

    it 'gives the pid of the spawned minion' do
      expect(sut.call).to eq(pid)
    end

    context 'when the silo has no agent row' do
      let(:row) { nil }

      it 'builds the minion with no name' do
        mock(Dude::Local::Minion).new.with_no_args { minion }
        sut.call
      end
    end

    context 'when the agents list fails' do
      before do
        stub(agents).by_session('sid') { raise Dude::Local::Agents::Error }
      end

      it 'builds the minion with no name and still spawns' do
        mock(Dude::Local::Minion).new.with_no_args { minion }
        expect(sut.call).to eq(pid)
      end
    end

    context 'when there are no rows' do
      let(:rows) { [] }

      it 'gives no pid' do
        expect(sut.call).to be_nil
      end

      it 'spawns nothing' do
        dont_allow(Process).spawn
        sut.call
      end
    end

    context 'when the local is not writable' do
      before { stub(block).writable? { false } }

      it 'spawns nothing' do
        dont_allow(Process).spawn
        sut.call
      end
    end

    context 'when the spawn fails' do
      before { stub(Process).spawn { raise Errno::ENOENT } }

      it 'gives no pid' do
        expect(sut.call).to be_nil
      end
    end
  end
end
