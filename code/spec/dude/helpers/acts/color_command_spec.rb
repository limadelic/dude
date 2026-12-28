require_relative '../../../spec_helper'
require_relative '../../../../lib/dude/helpers/acts/color_command'
require_relative '../../../../lib/dude/terminal'

module Dude
  module Helpers
    module Acts
      describe ColorCommand do
        let(:sut) { described_class.new(words, registry) }
        let(:run) { sut.call }
        let(:words) { %w[idol fig.finch color green] }
        let(:registry) { Object.new }
        let(:targets) { Object.new }
        let(:selection) { Object.new }
        let(:calls) { [] }
        let(:job) { { sessionId: 'sid', resumeSessionId: nil, color: 'green' } }
        let(:green) { "  \e[38;2;0;0;0;48;2;22;163;74mgreen\e[0m" }
        let(:lost) { 'lark has no session' }
        let(:refusal) { "run this in a dude's session, with ! in front\n" }
        let(:order) do
          [[:paint, 'l1', 'green'], [:paint, 'f1', 'green'], [:list]]
        end
        let(:paints) { { 'l1' => true, 'f1' => true } }
        let(:dudes) do
          [
            Target.move_target('lark', 'l1', 'fig'),
            Target.move_target('finch', 'f1', 'fig')
          ]
        end

        def aim(set)
          stub(Target).targets(words, registry) { targets }
          stub(targets).call { set }
        end

        def paint_all
          stub(Dudes).paint do |id, color|
            calls << [:paint, id, color]
            painter(paints.fetch(id))
          end
        end

        def list_all
          stub(Selection).new(words, registry) { selection }
          stub(selection).call { calls << [:list] }
        end

        def painter(ok)
          Object.new.tap { |object| stub(object).call { ok } }
        end

        def shown
          run
          0
        rescue SystemExit => error
          error.status
        end

        def status = shown

        describe 'without a filter' do
          let(:words) { %w[color] }

          before do
            stub(env).session { 'sid' }
            stub(dudes_module.paint_class).job_of('sid') { job }
            dont_allow(Dudes).paint
            dont_allow(Selection).new
          end

          context 'when the caller has a color' do
            before { mock(terminal).puts(green) }

            it('prints the color of the caller') { run }

            it('paints nothing and lists nothing') { run }
          end

          context 'when the caller has no color key' do
            let(:job) { { sessionId: 'sid', resumeSessionId: nil, color: nil } }

            before { mock(terminal).puts('  default') }

            it('prints default') { run }
          end

          context 'when the caller has no session' do
            let(:job) { nil }

            it 'aborts with no session' do
              expect_abort(refusal) { run }
            end
          end
        end

        describe 'with a color' do
          let(:words) { %w[color red] }

          before do
            stub(env).session { 'sid' }
            stub(dudes_module.paint_class).job_of('sid') { job }
            mock(Dudes).paint('sid', 'red') { painter(true) }
          end

          it 'paints the caller only' do
            run
          end
        end

        describe '#call' do
          before do
            aim(dudes)
            paint_all
            list_all
          end

          context 'with the whole set' do
            before { run }

            it 'paints each dude of the set, then lists the set' do
              expect(calls).to eq(order)
            end
          end

          context 'with another color in the words' do
            let(:words) { %w[idol fig.finch color red] }
            let(:red) do
              [[:paint, 'l1', 'red'], [:paint, 'f1', 'red'], [:list]]
            end

            it 'paints each dude of the set the color of the words' do
              expect { run }.to change { calls }.to(red)
            end
          end

          context 'when a dude has no session before a good one' do
            let(:paints) { { 'l1' => false, 'f1' => true } }

            before do
              mock(terminal).puts(lost)
              mock(terminal).exit(1) { raise SystemExit.new(1) }
            end

            it('names the dude') { shown }

            it 'exits 1' do
              expect(status).to eq 1
            end

            it 'still paints the good dude, then lists the set' do
              expect { status }.to change { calls }.to(order)
            end
          end

          context 'when a dude has no id' do
            let(:dudes) do
              [Target.move_target('lark', nil, 'fig')]
            end

            before do
              mock(terminal).puts(lost)
              mock(terminal).exit(1) { raise SystemExit.new(1) }
            end

            it 'paints nothing, then lists the set' do
              expect { status }.to change { calls }.to([[:list]])
            end

            it 'exits 1' do
              expect(status).to eq 1
            end
          end

          context 'when the set is empty' do
            let(:dudes) { [] }

            before { run }

            it 'paints nothing, then lists the set' do
              expect(calls).to eq([[:list]])
            end

            it 'does not exit' do
              run
            end
          end
        end

        describe 'when the set is everybody' do
          let(:everyone) { described_class.new(%w[ls color green], registry) }
          let(:refusal) { 'that means more than one dude: name one' }

          before do
            dont_allow(Target).targets
            dont_allow(Selection).new
          end

          it 'refuses it before it paints anything' do
            must_refuse(refusal) { everyone.call }
          end
        end

        describe 'when the set takes -color' do
          let(:words) { %w[ls -color color green] }

          before do
            aim([])
            stub(Selection).new(words, registry) { selection }
            stub(selection).call { nil }
          end

          it 'does not refuse the set' do
            run
          end
        end

        describe 'bare color outside a session' do
          let(:words) { %w[color] }
          let(:ann) { Target.move_target('ann', 'sid', nil) }
          let(:holder) { grammar.target }
          let(:here) { [ann] }

          before do
            stub(env).session { nil }
            stub(dudes_module.paint_class).job_of('sid') { job }
            dont_allow(dudes_module.paint_class).job_of(nil)
            stub(targets).call { here }
            mock(Target).targets(holder, registry, takeover: false) { targets }
            dont_allow(dudes_module.aside).takeover
          end

          context 'when the holder has a session' do
            before { mock(terminal).puts(green) }

            it('reads the live holder and takes no removed dude over') { run }
          end

          context 'when the holder has no session' do
            let(:job) { nil }

            it 'aborts with the line of the holder' do
              expect_abort("ann has no session\n") { run }
            end
          end

          context 'with no dude in the set' do
            let(:here) { [] }
            let(:default) { grammar.default }

            it 'aborts with no dude named the default' do
              expect_abort("no dude named #{default}\n") { run }
            end
          end
        end

        describe 'outside a session' do
          before do
            stub(env).session { nil }
            dont_allow(Target).targets
            dont_allow(Selection).new
          end

          context 'with a set and no color' do
            let(:words) { %w[idol color] }

            before do
              mock(terminal).warn(usage.text)
              mock(terminal).exit(1) { raise SystemExit.new(1) }
            end

            it('shows the usage') { status }
          end

          context 'with a color' do
            let(:words) { %w[color red] }

            before { stub(dudes_module.paint_class).job_of(nil) { nil } }

            it 'aborts with no session' do
              expect_abort(refusal) { run }
            end
          end
        end

        describe 'a dude with no dom' do
          let(:words) { %w[idol finch color green] }

          before do
            aim([Target.move_target('finch', 'f1', nil)])
            stub(Selection).new(words, registry) { selection }
            stub(selection).call { nil }
            mock(Dudes).paint('f1', 'green') { painter(true) }
          end

          it 'paints the dude green' do
            run
          end
        end
      end
    end
  end
end
