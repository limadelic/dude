require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/interface/commands/power/pending'

module Dude
  module Interface
    module Commands
      module Power
        describe Pending do
          let(:sut) { described_class.new(words, retired, caller_id) }
          let(:words) { %w[otter] }
          let(:picked) { words }
          let(:names) { %w[otter] }
          let(:caller_id) { nil }
          let(:retired) { Object.new }
          let(:parentage) { Object.new }
          let(:selection) { Object.new }
          let(:full) do
            {
              'otter' => { 'id' => 'o1', 'dom' => 'plum' },
              'gull' => { 'id' => 'g1', 'dom' => 'plum' },
              'fig' => { 'id' => 'f1', 'dom' => 'plum', 'was' => 'moth' },
              'wren' => { 'id' => 'w1', 'dom' => 'plum', 'was' => 'moth' }
            }
          end
          let(:roster) { full }
          let(:otter) { ['otter', 'o1', '/fixture/plum'] }
          let(:gull) { ['gull', 'g1', '/fixture/plum'] }
          let(:fig) { ['fig', 'f1', '/fixture/plum'] }
          let(:wren) { ['wren', 'w1', '/fixture/plum'] }

          before do
            stub(Target::Selection).new(picked, retired) { selection }
            stub(selection).dude_names(every: true) { names }
            stub(retired).roster { roster }
            stub(retired).parentage { parentage }
            stub(parentage).dom('otter') { 'plum' }
            stub(parentage).dom('gull') { 'plum' }
            stub(parentage).dom('fig') { 'plum' }
            stub(parentage).dom('wren') { 'plum' }
            stub(Dudes::Birth::StartFolder).of('otter', 'plum', retired) {
              '/fixture/plum'
            }
            stub(Dudes::Birth::StartFolder).of('gull', 'plum', retired) {
              '/fixture/plum'
            }
            stub(Dudes::Birth::StartFolder).of('fig', 'plum', retired) {
              '/fixture/plum'
            }
            stub(Dudes::Birth::StartFolder).of('wren', 'plum', retired) {
              '/fixture/plum'
            }
          end

          describe '#call' do
            it('gives a dude by name') { expect(sut.call).to eq [otter] }

            context 'when the word is the name before' do
              let(:words) { %w[moth] }
              let(:picked) { %w[fig] }
              let(:names) { %w[fig] }
              let(:roster) { full.reject { |name, _| name == 'wren' } }

              it('gives the dude that had that name') do
                expect(sut.call).to eq [fig]
              end
            end

            context 'when two dudes had the same name before' do
              let(:words) { %w[moth] }
              let(:picked) { %w[wren] }
              let(:names) { %w[wren] }

              it('gives the last row') { expect(sut.call).to eq [wren] }
            end

            context 'when another dude had the name before' do
              let(:roster) do
                full.merge('fig' => { 'id' => 'f1', 'was' => 'otter' })
              end

              it 'gives the dude that has the name now' do
                expect(sut.call).to eq [otter]
              end
            end

            context 'when the words are a dom' do
              let(:words) { %w[dom plum] }
              let(:picked) { %w[dom plum] }
              let(:names) { %w[otter gull] }

              it("gives dom's dudes") { expect(sut.call).to eq [otter, gull] }
            end

            context 'when the caller is one of the dudes' do
              let(:names) { %w[gull otter] }
              let(:caller_id) { 'g1' }

              it('gives caller last') { expect(sut.call).to eq [otter, gull] }
            end

            context 'when the caller is first of three' do
              let(:names) { %w[fig otter gull] }
              let(:caller_id) { 'f1' }

              it 'gives the caller last and keeps the order of the others' do
                expect(sut.call).to eq [otter, gull, fig]
              end
            end

            context 'when the row has no id' do
              let(:roster) { { 'otter' => { 'dom' => 'plum' } } }
              let(:id_less) { [['otter', nil, '/fixture/plum']] }

              it('gives the row with no id') { expect(sut.call).to eq id_less }
            end

            context 'when the dude has no dom' do
              let(:home_row) { ['otter', 'o1', '/fixture/home'] }

              before do
                stub(parentage).dom('otter') { nil }
                stub(Dudes::Birth::StartFolder).of('otter', nil, retired) {
                  '/fixture/home'
                }
              end

              it('gives the folder for no dom') do
                expect(sut.call).to eq [home_row]
              end
            end

            context 'when no dude is picked' do
              let(:names) { [] }

              it('gives nothing') { expect(sut.call).to eq [] }
            end
          end
        end
      end
    end
  end
end
