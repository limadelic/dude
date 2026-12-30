require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/interface/commands/acts/color_command'
require_relative '../../../../../lib/dude/terminal'

module Dude
  module Interface
    module Commands
      module Acts
        describe ColorCommand do
          let(:sut) { described_class.new(words, registry) }
          let(:run) { sut.call }
          let(:words) { %w[idol fig.finch color green] }
          let(:registry) { Object.new }
          let(:targets) { Object.new }
          let(:selection) { Object.new }
          let(:calls) { [] }
          let(:job) {
            { sessionId: 'sid', resumeSessionId: nil, color: 'green' }
          }
          let(:green) { "  \e[38;2;0;0;0;48;2;22;163;74mgreen\e[0m" }
          let(:lost) { 'lark has no session' }
          let(:refusal) { "run this in a dude's session, with ! in front" }
          let(:order) do
            [[:paint, 'l1', 'green'], [:paint, 'f1', 'green'], [:list]]
          end
          let(:paints) { { 'l1' => true, 'f1' => true } }
          let(:dudes) do
            [
              Dudes::Moves::MoveTarget.new('lark', 'l1', 'fig'),
              Dudes::Moves::MoveTarget.new('finch', 'f1', 'fig')
            ]
          end

          def aim(set)
            stub(Target::Targets).new(words, registry) { targets }
            stub(targets).call { set }
          end

          def paint_all
            stub(Dudes::Paint).new do |id, color|
              calls << [:paint, id, color]
              painter(paints.fetch(id))
            end
          end

          def list_all
            stub(Target::Selection).new(words, registry) { selection }
            stub(selection).call { calls << [:list] }
          end

          def painter(ok)
            Object.new.tap { |object| stub(object).call { ok } }
          end

          def status
            run
            0
          rescue SystemExit => error
            error.status
          end

          describe 'without a filter' do
            let(:words) { %w[color] }

            before do
              stub(Env).session { 'sid' }
              stub(Dudes::Paint).job_of('sid') { job }
              dont_allow(Dudes::Paint).new
              dont_allow(Target::Selection).new
            end

            context 'when the caller has a color' do
              before { mock(Terminal).puts(green) }

              it('prints the color of the caller') { run }

              it('paints nothing and lists nothing') { run }
            end

            context 'when the caller has no color key' do
              let(:job) {
                { sessionId: 'sid', resumeSessionId: nil, color: nil }
              }

              before { mock(Terminal).puts('  default') }

              it('prints default') { run }
            end

            context 'when the caller has no session' do
              let(:job) { nil }

              it 'refuses a bare color when the session has no job' do
                expect { run }.to raise_error(Dudes::NoDude, refusal)
              end
            end
          end

          describe 'with a color' do
            let(:words) { %w[color red] }

            before do
              stub(Env).session { 'sid' }
              stub(Dudes::Paint).job_of('sid') { job }
              mock(Dudes::Paint).new('sid', 'red') { painter(true) }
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
                mock(Terminal).puts(lost)
                mock(Terminal).exit(1) { raise SystemExit.new(1) }
              end

              it('names the dude') { status }

              it 'exits 1' do
                expect(status).to eq 1
              end

              it 'still paints the good dude, then lists the set' do
                expect { status }.to change { calls }.to(order)
              end
            end

            context 'when a dude has no id' do
              let(:dudes) do
                [Dudes::Moves::MoveTarget.new('lark', nil, 'fig')]
              end

              before do
                mock(Terminal).puts(lost)
                mock(Terminal).exit(1) { raise SystemExit.new(1) }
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
              dont_allow(Target::Targets).new
              dont_allow(Target::Selection).new
            end

            it 'refuses it before it paints anything' do
              must_refuse(refusal) { everyone.call }
            end
          end

          describe 'when the set takes -color' do
            let(:words) { %w[ls -color color green] }

            before do
              aim([])
              stub(Target::Selection)
                .new(words, registry) { selection }
              stub(selection).call { nil }
            end

            it 'does not refuse the set' do
              run
            end
          end

          describe 'bare color outside a session' do
            let(:words) { %w[color] }
            let(:ann) { Dudes::Moves::MoveTarget.new('ann', 'sid', nil) }
            let(:here) { [ann] }

            before do
              stub(Env).session { nil }
              stub(Dudes::Paint).job_of('sid') { job }
              dont_allow(Dudes::Paint).job_of(nil)
              stub(targets).call { here }
              mock(Target::Targets).new(
                Grammar::Names::DefaultName::TARGET,
                registry, takeover: false
              ) { targets }
              dont_allow(Dudes::Moves::Aside).takeover
            end

            context 'when the holder has a session' do
              before { mock(Terminal).puts(green) }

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

              let(:default) { Grammar::Name::DEFAULT }

              before do
                stub(registry).removed_rows { {} }
                stub(Dudes::NoDude).named(default, registry) do
                  StandardError.new("no dude named #{default}")
                end
              end

              let(:text) { "no dude named #{default}" }

              it('refuses with no dude named the default') do
                expect { run }.to raise_error(StandardError, text)
              end
            end
          end

          describe 'outside a session' do
            before do
              stub(Env).session { nil }
              dont_allow(Target::Targets).new
              dont_allow(Target::Selection).new
            end

            context 'with a set and no color' do
              let(:words) { %w[idol color] }

              before do
                mock(Terminal).warn(Usage::TEXT)
                mock(Terminal).exit(1) { raise SystemExit.new(1) }
              end

              it('shows the usage') { status }
            end

            context 'with a color' do
              let(:words) { %w[color red] }

              before { stub(Dudes::Paint).job_of(nil) { nil } }

              it 'refuses a color with a word outside a session' do
                expect { run }.to raise_error(Dudes::NoDude, refusal)
              end
            end
          end

          describe 'a dude with no dom' do
            let(:words) { %w[idol finch color green] }

            before do
              aim([Dudes::Moves::MoveTarget.new('finch', 'f1', nil)])
              stub(Target::Selection)
                .new(words, registry) { selection }
              stub(selection).call { nil }
              mock(Dudes::Paint).new('f1', 'green') { painter(true) }
            end

            it 'paints the dude green' do
              run
            end
          end
        end
      end
    end
  end
end
