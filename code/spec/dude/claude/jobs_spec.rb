require_relative '../../spec_helper'
require_relative '../../../lib/dude/claude/jobs'

module Dude
  module Claude
    describe Jobs do
      let(:jobs) { described_class.new }
      let(:home) { '/home/robin/.claude' }
      let(:dir) { "#{home}/jobs/kelp" }
      let(:state) { { 'name' => 'kelp' } }

      before { stub(Env).home { '/home/robin' } }

      context 'with a job' do
        before do
          stub(Files).glob("#{home}/jobs/*/state.json") do
            ["#{dir}/state.json"]
          end
          stub(Files).read("#{dir}/state.json") { '{"name":"kelp"}' }
        end

        it('pairs dir with state') { expect(jobs.states).to eq([[dir, state]]) }
      end

      context 'with a parent transcript' do
        let(:path) { "#{dir}/parent-transcript.jsonl" }
        let(:found) { jobs.carry(dir) }

        before do
          stub(Files).glob(path) { [path] }
          stub(Files).foreach(path) { ['line one'].each }
        end

        it('has the lines of the parent') do
          expect(found.to_a).to eq(['line one'])
        end
      end

      context 'with no session id' do
        before { dont_allow(Files).glob }

        it('has no lines') { expect(jobs.transcript(nil)).to eq([]) }
      end

      context 'with two transcripts for a session' do
        let(:first) { "#{home}/projects/a/s1.jsonl" }
        let(:second) { "#{home}/projects/b/s1.jsonl" }
        let(:found) { jobs.transcript('s1') }

        before do
          stub(Files).glob("#{home}/projects/*/s1.jsonl") { [first, second] }
          stub(Files).foreach(first) { ['first line'].each }
        end

        it('reads the first one') { expect(found.to_a).to eq(['first line']) }
      end

      context 'with no transcript for a session' do
        before { stub(Files).glob("#{home}/projects/*/s1.jsonl") { [] } }

        it('has no lines') { expect(jobs.transcript('s1')).to eq([]) }
      end
    end
  end
end
