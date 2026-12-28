require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/dudes/talk/gate'

module Dude
  module Dudes
    module Talk
      describe Gate do
        let(:registry) { Object.new }
        let(:sender) { 'dew' }
        let(:fork) { 'dew ⑂ work' }
        let(:dune_fork) { 'dune.sage ⑂ work' }
        let(:receiver) { 'dune.sage' }
        let(:full) { "target: a\nsteps: b\nexpected: c" }
        let(:short) { "target: a\nsteps: b" }
        let(:mid) { "the target: a\nsteps: b\nexpected: c" }
        let(:list) { "- target: a\n* steps: b\n1. expected: c" }
        let(:bold) { "**target:** a\n**steps**: b\nexpected: c" }
        let(:caps) { "TARGET: a\nSteps: b\nExpected: c" }
        let(:dew_file) { '' }
        let(:text) { Object.new }
        let(:dune_file) { "- does: charts\n- needs: target, steps, expected\n" }
        let(:disk) do
          {
            '/dune/CLAUDE.md' => dune_file,
            '/dew/CLAUDE.md' => dew_file,
            '/pine/CLAUDE.md' => dew_file
          }
        end
        let(:rows) do
          {
            'dew' => { 'home' => '/dew', 'dom' => 'reef' },
            'dew ⑂ work' => { 'parent' => 'dew', 'fork' => 'work' },
            'pine.dew' => { 'home' => '/pine', 'dom' => 'pine' },
            'kid' => { 'home' => '/kid', 'dom' => 'reef' },
            'dune.sage' => { 'home' => '/dune', 'dom' => 'reef' },
            'dune.sage ⑂ work' => { 'parent' => 'dune.sage', 'fork' => 'work' }
          }
        end
        let(:only_dew) { 'only dew talks to sage, send it to dew' }
        let(:no_charts) do
          'sage only does charts, with target:, steps: and expected:'
        end

        before do
          stub(registry).load
          stub(registry).roster { rows }
          stub(Local).text { text }
          stub(text).read { |path| disk.fetch(path, '') }
        end

        def gate(from: sender, to: receiver, msg: full)
          described_class.new(from, to, msg, registry).reason
        end

        def from(name) = gate(from: name)

        def re(from) = gate(from: from, msg: 're: x')

        def hi(from: sender, to: receiver) = gate(from: from, to: to, msg: 'hi')

        context 'when the receiver has from' do
          let(:dune_file) { "- from: dew\n" }

          it('passes the from role') { expect(gate).to be_nil }
          it('passes a fork of the from') { expect(from(fork)).to be_nil }
          it('refuses a stranger') { expect(from('kid')).to eq only_dew }
          it('refuses another dom') { expect(from('pine.dew')).to eq only_dew }
          it('refuses a re: stranger') { expect(re('kid')).to eq only_dew }
        end

        context 'when the receiver needs words' do
          it('passes all labels') { expect(gate).to be_nil }
          it('refuses a missing label') do
            expect(gate(msg: short)).to eq no_charts
          end
          it('refuses label mid sentence') do
            expect(gate(msg: mid)).to eq no_charts
          end
          it('accepts a list mark') { expect(gate(msg: list)).to be_nil }
          it('accepts bold labels') { expect(gate(msg: bold)).to be_nil }
          it('accepts any case') { expect(gate(msg: caps)).to be_nil }
          it('passes a re: message') { expect(gate(msg: 're: done')).to be_nil }
          it('skips rule 2 with no message') do
            expect(gate(msg: nil)).to be_nil
          end
          it('reads a fork receiver') do
            expect(hi(to: dune_fork)).to eq no_charts
          end
        end

        context 'when the sender answers' do
          let(:dew_file) { "- from: sage\n" }

          it('passes an answer') { expect(hi).to be_nil }
          it('refuses another dom') do
            expect(hi(from: 'pine.dew')).to eq no_charts
          end
        end

        context 'when there is no sender or no file' do
          let(:dune_file) { '' }

          it('passes with no sender') { expect(hi(from: nil)).to be_nil }
          it('passes an unknown receiver') do
            expect(hi(to: 'ghost.sage')).to be_nil
          end
          it('passes a receiver with no file') { expect(hi).to be_nil }
        end

        describe '.check' do
          let(:desk) { Object.new }
          let(:caller_name) { 'kid' }
          let(:check) { described_class.check('dune.sage', 'hi', registry) }

          before do
            stub(Env).session { '1a2b3c4d' }
            mock(Minion).desk(nil) { desk }
            mock(desk).name('1a2b3c4d') { caller_name }
          end

          context 'when the receiver has from' do
            let(:dune_file) { "- from: dew\n" }

            it('refuses a dude that is not from') do
              expect(check).to eq only_dew
            end

            context 'when the caller is the from role' do
              let(:caller_name) { 'dew' }

              it('passes') { expect(check).to be_nil }
            end

            context 'when the caller is no dude' do
              let(:caller_name) { nil }

              it('passes') { expect(check).to be_nil }
            end

            context 'when the caller data cannot be read' do
              let(:caller_name) { raise Files::Broken }

              it('passes') { expect(check).to be_nil }
            end
          end
        end
      end
    end
  end
end
