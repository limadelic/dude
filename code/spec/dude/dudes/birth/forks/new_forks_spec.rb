require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/birth/forks/new_forks'

module Dude
  module Dudes
    module Birth
      module Forks
        describe NewForks do
          let(:sut) { described_class.new([otter], 'kit', registry) }
          let(:otter) { dude('otter') }
          let(:registry) { Object.new }
          let(:agents) { Object.new }
          let(:refusal) { Object.new }
          let(:lark_refusal) { Object.new }
          let(:creation) { Object.new }
          let(:words) { nil }

          before do
            stub(Claude::Agents).new { agents }
            stub(agents).rows('--all') { [] }
            stub(Refusal).new(otter, 'otter ⑂ kit', registry, []) { refusal }
            stub(refusal).call { words }
          end

          def dude(name)
            Object.new.tap { |found| stub(found).name { name } }
          end

          context 'when the dude is refused' do
            let(:words) { 'otter is a fork' }

            it 'prints the refusal' do
              expect { sut.call }.to output("otter is a fork\n").to_stderr
            end

            context 'with a quiet screen' do
              before do
                stub(Warning).warn
                dont_allow(Creation).of(otter, 'kit', registry)
              end

              it('gives the dude back') { expect(sut.call).to eq([otter]) }
              it('makes no fork') { sut.call }
            end
          end

          context 'when the dude can be forked' do
            before do
              mock(Creation).of(otter, 'kit', registry) { creation }
            end

            context 'when the fork is made' do
              before { mock(creation).call { true } }

              it('gives no dude back') { expect(sut.call).to eq([]) }
            end

            context 'when the fork fails' do
              before { mock(creation).call { false } }

              it 'gives the dude back when the fork fails' do
                expect(sut.call).to eq([otter])
              end
            end
          end

          context 'when a set has two dudes' do
            let(:lark) { dude('lark') }
            let(:sut) { described_class.new([otter, lark], 'kit', registry) }

            before do
              stub(Refusal).new(lark, 'lark ⑂ kit', registry, []) do
                lark_refusal
              end
              stub(lark_refusal).call { nil }
              stub(Creation).of(lark, 'kit', registry) { creation }
            end

            context 'when one dude of the set is refused' do
              let(:words) { 'otter is a fork' }

              context 'when the other fork is made' do
                before { stub(creation).call { true } }

                it 'prints the refusal of the refused dude' do
                  expect { sut.call }.to output("otter is a fork\n").to_stderr
                end

                context 'with a quiet screen' do
                  before { stub(Warning).warn }

                  it 'gives back the refused one' do
                    expect(sut.call).to eq([otter])
                  end
                end
              end

              context 'with a quiet screen' do
                before do
                  stub(Warning).warn
                  mock(creation).call { true }
                end

                it('makes the fork of the other dude') { sut.call }
              end
            end

            context 'when the first fork of a set fails' do
              let(:failing) { Object.new }

              before do
                stub(Creation).of(otter, 'kit', registry) { failing }
                stub(failing).call { false }
                mock(creation).call { true }
              end

              it 'goes on to the next dude and gives back the failed one' do
                expect(sut.call).to eq([otter])
              end
            end
          end
        end
      end
    end
  end
end
