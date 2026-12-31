require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/interface/commands/notes/list_edit'

module Dude
  module Interface
    module Commands
      module Notes
        describe ListEdit do
          let(:file) { '/fig/CLAUDE.local.md' }
          let(:own) { Object.new }

          def run(words) = ListEdit.new(words, nil, own: own).call

          def cut(number, text)
            mock(Files).write(file, text)
            run(%W[todo rm #{number}])
          end

          def refused(words, text)
            expect { run(words) }.to raise_error(Refusal, text)
          end

          def refuse(words)
            dont_allow(Files).write
            expect { run(words) }.to raise_error(Refusal)
          end

          before do
            stub(own).name { 'lark' }
            stub(own).path { file }
            stub(Local::Text).read { "## Todo\n\n- grow\n- call\n" }
            stub(Local::Recap::Lock).key { 'lock' }
            stub(Local::Recap::Lock).new { lock }
            stub(lock).call { |&block| block.call }
            stub(Local::Body).numbered?(anything) { true }
          end

          let(:lock) { Object.new }

          it 'cuts the numbered item and writes the rest' do
            cut(1, "## Todo\n\n- call\n")
          end

          it 'refuses a number that is not in the list' do
            expect { run(%w[todo rm 9]) }.to raise_error(Refusal, /no item 9/)
          end

          it 'writes nothing when a number is missing' do
            refuse(%w[todo rm 9])
          end

          context 'when a section has no bullets' do
            let(:riley_text) do
              'riley cannot be numbered, change it with: dude set riley WORDS'
            end
            let(:locals_text) do
              'locals cannot be numbered, cut a line with: dude set KEY off'
            end

            before do
              stub(Local::Body).numbered?('riley') { false }
              stub(Local::Body).numbered?('locals') { false }
            end

            it('refuses riley') { refused(%w[riley set 1 x], riley_text) }

            it('refuses locals') { refused(%w[locals rm 1], locals_text) }
          end

          it 'refuses a cut through a name that is not a dude' do
            refuse(%w[solos todo rm 1])
          end

          it 'refuses a set through a name that is not a dude' do
            refuse(%w[solos todo set 1 words])
          end
        end
      end
    end
  end
end
