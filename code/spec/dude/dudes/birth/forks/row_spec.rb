require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/birth/forks/row'

module Dude
  module Dudes
    module Birth
      module Forks
        describe Row do
          let(:dude) { Object.new }
          let(:dom) { 'fig' }
          let(:sut) { described_class.new('otter ⑂ kit', dude, 'kit') }
          let(:writer) { Object.new }
          let(:row) { { 'dom' => 'fig', 'parent' => 'otter', 'fork' => 'kit' } }

          before do
            stub(dude).name { 'otter' }
            stub(dude).dom { dom }
            stub(Roster).new { writer }
          end

          context 'when the fork is held' do
            before { mock(writer).add('dudes', 'otter ⑂ kit', row) }

            it('adds the row with no id') { sut.hold }
          end

          context 'when the fork is seated' do
            before do
              mock(writer).add('dudes', 'otter ⑂ kit', row.merge('id' => 'k9'))
            end

            it('adds the row with the id of the fork') { sut.seat('k9') }
          end

          context 'when the fork is dropped' do
            before { mock(writer).drop('dudes', 'otter ⑂ kit') }

            it('drops the row') { sut.drop }
          end

          context 'when the parent has no dom' do
            let(:dom) { nil }

            before do
              mock(writer).add('dudes', 'otter ⑂ kit', row.except('dom'))
            end

            it('adds the row with no dom key') { sut.hold }
          end
        end
      end
    end
  end
end
