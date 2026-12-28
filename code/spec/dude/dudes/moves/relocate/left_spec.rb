require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/dudes/moves/relocate/dom'

module Dude
  module Dudes
    module Moves
      module Relocate
        describe Dom do
          let(:sut) { described_class.new('wren', 'fig', 'plum', '/wren') }
          let(:path) { '/wren/CLAUDE.md' }

          before do
            stub(Files).file?(path) { true }
            stub(Files).binread(path) { "You are wren, a solo of fig.\nkeep".b }
          end

          describe 'a CLAUDE.md that cannot be written' do
            before do
              stub(Files).binwrite { raise Files::Refused }
              mock(Terminal).puts("left: #{path}")
            end

            it('says that it is left and raises nothing') { sut.call }
          end

          describe 'a CLAUDE.md that can be written' do
            let(:text) { "You are wren, a solo of plum.\nkeep" }

            before do
              mock(Files).binwrite(path, text.b)
              dont_allow(Terminal).puts
            end

            it('prints nothing') { sut.call }
          end
        end
      end
    end
  end
end
