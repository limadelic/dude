require 'stringio'
require_relative '../../spec_helper'
require_relative '../../../lib/dude/local/writer'
require_relative '../../../lib/dude/local/block'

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
  let(:runner) { Object.new }
  let(:results) { [true, true] }
  let(:spent) { [] }
  let(:hits) do
    "local/shape row is under no section\n" \
    'local/linelen over 200 characters'
  end
  let(:clock) { [0] }
  let(:limit) { Dude::Local::Runner::LIMIT }
  let(:limits) { [] }
  let(:runs) { [] }
  let(:file) { StringIO.new }
  let(:order) do
    [
      described_class::ORDER, *rows, "Local: #{path}",
      "Run `eli rules local` to read the rules. Write the local. " \
      "Then run `eli local #{path}` until it exits 0."
    ].join("\n")
  end

  before do
    stub(merge).rows { rows }
    stub(block).path { path }
    stub(block).writable? { true }
    stub(block).argv { %W[eli local #{path}] }
    stub(Tempfile).create('local') { |&run| run.call(file) }
    stub(Tempfile).create('hits') { |&run| run.call(StringIO.new(hits)) }
    stub(Process).clock_gettime(Process::CLOCK_MONOTONIC) { clock.first }
    stub(Dude::Local::Agents).new { agents }
    stub(agents).by_session('sid') { row }
    stub(Dude::Local::Minion).new { minion }
    stub(minion).command { argv }
    stub(minion).home { home }
    stub(Dude::Local::Runner).new do |argv, opts|
      runs << [argv, opts]
      runner
    end
    stub(runner).success? do |seconds|
      limits << seconds
      clock[0] += spent.shift || 0
      results.shift
    end
  end

  describe '#call' do
    it 'runs the minion with the claude command line' do
      sut.call
      expect(runs.first.first).to eq(argv)
    end

    it 'runs the minion in the silo home, with no output' do
      sut.call
      expect(runs.first.last).to include(
        chdir: home, out: File::NULL, err: File::NULL
      )
    end

    it 'gives the minion the order, the rows and the local to write' do
      sut.call
      expect(file.string).to eq(order)
    end

    it 'runs eli to check the local after the minion' do
      sut.call
      expect(runs.last.first).to eq(%W[eli local #{path}])
    end

    context 'when the local is an idol or core own local' do
      before { stub(block).argv { %W[eli local role #{path}] } }

      it 'runs eli with the role word' do
        sut.call
        expect(runs.last.first).to eq(%W[eli local role #{path}])
      end

      it 'tells the minion the same eli command' do
        sut.call
        expect(file.string)
          .to end_with("Then run `eli local role #{path}` until it exits 0.")
      end
    end

    context 'when the local is a solo own local' do
      before { stub(block).argv { %W[eli local gig #{path}] } }

      it 'runs eli with the gig word' do
        sut.call
        expect(runs.last.first).to eq(%W[eli local gig #{path}])
      end
    end

    context 'when the silo is a fork' do
      let(:path) { '/fixture/wren/home/CLAUDE.local.moss.md' }
      let(:claude) { '/fixture/.claude' }
      let(:input) do
        {
          'session_id' => 'sid', 'name' => 'wren ⑂ moss',
          'cwd' => '/fixture/wren/home'
        }
      end
      let(:registry) { Object.new }
      let(:roster) do
        {
          'wren' => { 'type' => 'core', 'home' => '/fixture/wren/home' },
          'wren ⑂ moss' => { 'parent' => 'wren', 'fork' => 'moss' }
        }
      end
      let(:sut) do
        described_class.new(
          input, merge, Dude::Local::Block.new(input, claude, roster)
        )
      end

      before do
        stub(Dude::Transcript::SiloRegistry).new { registry }
        stub(registry).load
        stub(registry).roster { roster }
        stub(registry).doms { {} }
        stub(File).realpath(anything) { |dir| dir }
        stub(File).exist?(anything) { false }
        stub(File).exist?(path) { true }
      end

      it "runs eli with the fork's own local, not the parent's" do
        sut.call
        expect(runs.map(&:first).last).to eq(%W[eli local #{path}])
      end
    end

    it 'gives true when the minion and eli exit 0' do
      expect(sut.call).to be(true)
    end

    it 'gives the minion the whole limit' do
      sut.call
      expect(limits.first).to eq(limit)
    end

    context 'when the minion takes part of the limit' do
      let(:spent) { [200, 0] }

      it 'gives eli only the time left, so the write stays within the limit' do
        sut.call
        expect(limits.last).to eq(limit - 200)
      end
    end

    context 'when the minion uses the whole limit' do
      let(:spent) { [limit, 0] }

      it 'runs no eli and gives false' do
        expect(sut.call).to be(false)
        expect(runs.size).to eq(1)
      end
    end

    context 'when the minion exits non-zero' do
      let(:results) { [false] }

      it 'gives false and does not run eli' do
        expect(sut.call).to be(false)
        expect(runs.size).to eq(1)
      end
    end

    context 'when the first check fails and the second passes' do
      let(:results) { [true, false, true, true] }

      it 'runs the minion again on the same file, with the hits' do
        sut.call
        expect(runs.size).to eq(4)
        expect(runs[2].first).to eq(argv)
        expect(file.string).to end_with(hits)
      end

      it 'gives true, so the marker moves' do
        expect(sut.call).to be(true)
      end

      it 'prints nothing' do
        expect { sut.call }.not_to output.to_stderr
      end
    end

    context 'when every check fails until the deadline' do
      let(:results) { [true, false, true, false] }
      let(:spent) { [0, 0, limit / 2, limit / 2] }

      it 'gives false' do
        expect(sut.call).to be(false)
      end

      it 'prints the hits to stderr in one line' do
        expect { sut.call }.to output(
          "local: eli failed: local/shape row is under no section; " \
          "local/linelen over 200 characters\n"
        ).to_stderr
      end
    end

    context 'when a retry run fails' do
      let(:results) { [true, false, false] }

      it 'prints the last hits to stderr' do
        expect { sut.call }.to output(
          "local: eli failed: local/shape row is under no section; " \
          "local/linelen over 200 characters\n"
        ).to_stderr
      end

      it 'gives false and runs no more' do
        expect(sut.call).to be(false)
        expect(runs.size).to eq(3)
      end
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

      it 'builds the minion with no name and still runs' do
        mock(Dude::Local::Minion).new.with_no_args { minion }
        expect(sut.call).to be(true)
      end
    end

    context 'when there are no rows' do
      let(:rows) { [] }

      it 'gives false' do
        expect(sut.call).to be(false)
      end

      it 'runs nothing' do
        sut.call
        expect(runs).to be_empty
      end
    end

    context 'when the local is not writable' do
      before { stub(block).writable? { false } }

      it 'gives false' do
        expect(sut.call).to be(false)
      end

      it 'runs nothing' do
        sut.call
        expect(runs).to be_empty
      end
    end

    context 'when the run fails' do
      before { stub(Dude::Local::Runner).new { raise Errno::ENOENT } }

      it 'gives false' do
        expect(sut.call).to be(false)
      end
    end
  end
end
