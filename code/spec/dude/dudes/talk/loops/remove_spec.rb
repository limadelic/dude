require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/talk/loops/remove'

module Dude
  module Dudes
    describe Talk::Loops::Remove do
      let(:rows) do
        [
          ['wren', 'Every 10 minutes', 'ping', 'c0ffee42', 'one'],
          ['silo', 'At 07 minutes past the hour', 'beat', 'c7e638ea', 'two'],
          ['plum', 'Every hour', 'check', 'd3d3d3d3', 'three']
        ]
      end
      let(:sut) { described_class.new(rows) }
      let(:pair) { [1, 3] }
      let(:one) { [1] }
      let(:failure) { Talk::Loops::Remove::Error }
      let(:sent) { [] }
      let(:order) { %w[wren plum] }
      let(:live) { [] }
      let(:agents) { Object.new }

      before do
        stub(Claude::Agents).new { agents }
        stub(agents).rows.with_no_args { live }
      end

      def sender(name, kind)
        Object.new.tap do |object|
          stub(object).call { sent << name && kind }
        end
      end

      def yields(name)
        mock(Talk::Attempt).call(name) do |&block|
          block.call
          true
        end
      end

      def sends(name, id, kind)
        text = "run CronDelete with id #{id}"
        mock(Talk::Message).new(name, text, 'loops')
          .ordered { sender(name, kind) }
      end

      def shown(name, text, kind)
        "“#{text}” → #{kind == :held ? 'held by' : 'sent to'} #{name}"
      end

      def says(name, text, kind)
        mock(Talk::Message)
          .sent(name, text, kind) { shown(name, text, kind) }
      end

      def prints(name, text, kind)
        mock(Terminal).puts(shown(name, text, kind)).ordered
      end

      describe 'rm 1 3' do
        let(:sending) { sut.call(pair) }

        before do
          yields('wren')
          sends('wren', 'c0ffee42', :sent)
          says('wren', 'remove Every 10 minutes ping', :sent)
          prints('wren', 'remove Every 10 minutes ping', :sent)
          yields('plum')
          sends('plum', 'd3d3d3d3', :sent)
          says('plum', 'remove Every hour check', :sent)
          prints('plum', 'remove Every hour check', :sent)
        end

        it('sends in order') do
          expect { sending }.to change { sent }.to(order)
        end
        it('prints in order') { sut.call(pair) }
        it('returns true per row') do
          expect(sut.call(pair)).to eq([true, true])
        end
      end

      describe 'rm 1 3 when wren fails' do
        before do
          mock(Talk::Attempt).call('wren') { false }
          yields('plum')
          sends('plum', 'd3d3d3d3', :sent)
          says('plum', 'remove Every hour check', :sent)
          prints('plum', 'remove Every hour check', :sent)
        end

        it('prints row') { sut.call(pair) }
        it('returns false for wren') do
          expect(sut.call(pair)).to eq([false, true])
        end
      end

      describe 'rm 1 when the words to wren wait for a yes' do
        before do
          yields('wren')
          sends('wren', 'c0ffee42', :held)
          says('wren', 'remove Every 10 minutes ping', :held)
          prints('wren', 'remove Every 10 minutes ping', :held)
        end

        it('prints held') { sut.call(one) }
        it('returns true when held') { expect(sut.call(one)).to eq([true]) }
      end

      describe 'rm 1 when wren waits on a permission prompt' do
        let(:wait) do
          {
            'name' => 'wren', 'status' => 'waiting',
            'waitingFor' => 'permission prompt'
          }
        end
        let(:live) { [wait] }

        before do
          dont_allow(Talk::Message).new
          mock(Terminal).puts('wren waits on a prompt, attach to answer')
        end

        it('returns false and sends nothing') do
          expect(sut.call(one)).to eq([false])
        end
      end

      describe 'rm 1 in a terminal of width 29' do
        let(:rows) do
          [['wren', 'Every 10 minutes', "ping pong\nmore", 'c0ffee42', 'one']]
        end

        before do
          mock(Talk::Loops::Line).width { 29 }
          yields('wren')
          sends('wren', 'c0ffee42', :sent)
          says('wren', 'remove Every 10 minutes ping pong', :sent)
          mock(Terminal).puts('“remove Every 10 minutes ping').ordered
        end

        it('cuts to width') { sut.call(one) }
      end

      describe 'rm 1 of a loop with a long multi-line prompt' do
        let(:rows) do
          prompt = "Check the build\nthe red tests to the human\nthen stop"
          [['wren', 'Every 10 minutes', prompt, 'c0ffee42', 'one']]
        end

        let(:said) { 'remove Every 10 minutes Check the build' }

        before do
          yields('wren')
          sends('wren', 'c0ffee42', :sent)
          says('wren', said, :sent)
          prints('wren', said, :sent)
        end

        it('sends only the cron id') { sut.call(one) }
      end

      describe 'rm with a row that is not there' do
        before do
          dont_allow(Talk::Attempt).call
          dont_allow(Talk::Message).new
        end

        describe 'rm 1 9' do
          let(:numbers) { [1, 9] }
          let(:text) { 'no loop 9' }

          it('raises') do
            expect { sut.call(numbers) }.to raise_error(failure, text)
          end
        end

        describe 'rm 1 nope' do
          let(:numbers) { [1, 'nope'] }
          let(:text) { 'no loop nope' }

          it('raises') do
            expect { sut.call(numbers) }.to raise_error(failure, text)
          end
        end

        describe 'rm 1 0' do
          let(:numbers) { [1, 0] }
          let(:text) { 'no loop 0' }

          it('raises') do
            expect { sut.call(numbers) }.to raise_error(failure, text)
          end
        end
      end
    end
  end
end
