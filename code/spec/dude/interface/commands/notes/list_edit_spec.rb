require_relative '../../../../spec_helper'
require_relative '../../../../../lib/dude/interface/commands/notes/list_edit'

module Dude
  module Interface
    module Commands
      module Notes
        describe ListEdit do
          let(:texts) { Local::Text }
          let(:file) { '/fig/CLAUDE.local.md' }
          let(:own) { Object.new }

          def run(words) = ListEdit.new(words, nil, own: own).call

          def cut(number, text)
            mock(texts).write(file, text)
            run(%W[todo rm #{number}])
          end

          def refuse(words)
            dont_allow(texts).write
            expect { run(words) }.to raise_error(Refusal)
          end

          before do
            stub(own).name { 'lark' }
            stub(own).path { file }
            stub(texts).read { "## Todo\n\n- grow\n- call\n" }
            stub(Local::Recap::Lock).key { 'lock' }
            stub(Local::Recap::Lock).new { lock }
            stub(lock).call { |&block| block.call }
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

          it 'refuses riley, it cannot be numbered' do
            expect { run(%w[riley set 1 x]) }.to raise_error(Refusal, /riley/)
          end

          it 'names the dude in the riley refusal' do
            expect { run(%w[@ otter riley rm 1]) }.to raise_error(/dude otter/)
          end

          it 'refuses a cut through a name that is not a dude' do
            refuse(%w[solos todo rm 1])
          end

          it 'refuses a set through a name that is not a dude' do
            refuse(%w[solos todo set 1 words])
          end

          it('refuses a cut with no number') { refuse(%w[todo rm]) }

          context 'with a set of an item' do
            before { mock(Files).write(file, "## Todo\n\n- walk\n- call\n") }

            it('changes the numbered item') { run(%w[todo set 1 walk]) }
          end

          context 'with the name of another dude' do
            let(:words) { %w[@ otter todo rm 1] }
            let(:selection) { Object.new }

            before do
              stub(Target::Selection).new(words, nil) { selection }
              stub(selection).dude_names { ['otter'] }
              dont_allow(Files).write
            end

            it { expect { run(words) }.to raise_error(Refusal, /own local/) }
          end

          context 'with a named dude and no name for the caller' do
            let(:words) { %w[@ lark todo rm 1] }
            let(:selection) { Object.new }
            let(:named) { '/lark/CLAUDE.local.md' }

            before do
              stub(own).name { nil }
              stub(Target::Selection).new(words, nil) { selection }
              stub(selection).dude_names { ['lark'] }
              stub(Local::Resolver).path_of('lark') { named }
              mock(Files).write(named, "## Todo\n\n- call\n")
            end

            it { run(words) }
          end

          context 'with a live dude that has no local' do
            let(:words) { %w[@ sage todo rm 1] }
            let(:selection) { Object.new }
            let(:refusal) { raise_error(Refusal, 'sage has no local') }

            before do
              stub(own).name { nil }
              stub(Target::Selection).new(words, nil) { selection }
              stub(selection).dude_names { ['sage'] }
              stub(Local::Resolver).path_of('sage') { nil }
              dont_allow(Files).write
            end

            it('refuses to edit it') { expect { run(words) }.to refusal }
          end

          context 'with no name for the caller' do
            before do
              stub(own).name { nil }
              mock(Terminal).puts(file)
            end

            it('prints the file it cut') { cut(1, "## Todo\n\n- call\n") }
          end
        end
      end
    end
  end
end
