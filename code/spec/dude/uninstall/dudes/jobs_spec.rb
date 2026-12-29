require_relative '../../../spec_helper'
require 'dude/uninstall/dudes'

module Dude
  class Uninstall
    class Dudes
      describe Jobs do
        let(:sut) { described_class.new(live, paths) }
        let(:live) { Object.new }
        let(:paths) { Object.new }
        let(:real) { {} }
        let(:id) { 's1' }
        let(:job) { {} }
        let(:rows) { [{ 'name' => 'zed', 'state' => 'idle' }.merge(job)] }
        let(:reason) { sut.reason('ann', '/h/ann', id) }

        before { stub(paths).of(is_a(String)) { real[_1] } }

        describe '#reason' do
          before { mock(live).rows { rows } }

          it('has no reason for another dude') { expect(reason).to be_nil }

          context 'with no jobs' do
            let(:rows) { [] }

            it('does not run') { expect(reason).to be_nil }
          end

          context 'with two jobs of its name after another' do
            let(:rows) { super() + ([{ 'name' => 'ann' }] * 2) }

            it('runs') { expect(reason).to eq('runs now') }
          end

          context 'with no id in the roster' do
            let(:id) { nil }

            it('does not match a job with no id') { expect(reason).to be_nil }
          end

          context 'with a job of its name' do
            let(:job) { { 'name' => 'ann' } }

            it('runs') { expect(reason).to eq('runs now') }
          end

          context 'with a stopped job of its name' do
            let(:job) { { 'name' => 'ann', 'state' => 'stopped' } }

            it('does not run') { expect(reason).to be_nil }
          end

          context 'with its id as the session' do
            let(:job) { { 'sessionId' => 's1' } }

            it('runs') { expect(reason).to eq('runs now') }
          end

          context 'with its id as the job and another session' do
            let(:job) { { 'id' => 's1', 'sessionId' => 'other' } }

            it('runs') { expect(reason).to eq('runs now') }
          end

          context 'with a cwd at its home' do
            let(:job) { { 'cwd' => '/h/ann' } }

            it('runs') { expect(reason).to eq('runs now') }
          end

          context 'with a cwd inside its home' do
            let(:job) { { 'cwd' => '/h/ann/sub' } }

            it('runs') { expect(reason).to eq('runs now') }
          end

          context 'with a cwd in a home that starts the same' do
            let(:job) { { 'cwd' => '/h/ann2' } }

            it('does not run') { expect(reason).to be_nil }
          end

          context 'with a cwd that is a link to its home' do
            let(:job) { { 'cwd' => '/alias/ann' } }
            let(:real) { { '/alias/ann' => '/h/ann' } }

            it('runs') { expect(reason).to eq('runs now') }
          end

          context 'when its home has another real path' do
            let(:job) { { 'cwd' => '/real/ann' } }
            let(:real) { { '/h/ann' => '/real/ann' } }

            it('runs') { expect(reason).to eq('runs now') }
          end

          context 'when claude cannot run' do
            let(:rows) { nil }

            it('says so') { expect(reason).to eq('claude agents cannot run') }
          end

          it 'asks claude one time for two dudes' do
            expect([reason, sut.reason('bob', '/h/bob', id)]).to eq([nil, nil])
          end
        end

        context 'with nobody to check' do
          before { dont_allow(live).rows }

          it('does not ask claude') { expect(sut).to be_a(described_class) }
        end

        context 'with the real claude and paths' do
          let(:sut) { described_class.new }
          let(:job) { { 'cwd' => '/alias' } }

          before do
            mock(Live).rows { rows }
            stub(RealPath).of { '/h/ann' }
          end

          it('asks them') { expect(reason).to eq('runs now') }
        end
      end
    end
  end
end
