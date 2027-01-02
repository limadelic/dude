module Dude
  module Interface
    module Commands
      module Power
        Back = Dudes::Moves::Trash::Back
        Dom = Dudes::Moves::Trash::Dom
        Relaunch = Dudes::Sleep::Relaunch
        Retirement = Dudes::Dom::Retirement
        Roster = Dudes::Roster

        shared_context 'restore with stubs' do
          let(:sut) do
            described_class.new(words, registry, off: off, known: known)
          end
          let(:words) { %w[dom plum] }
          let(:registry) { Object.new }
          let(:off) { Object.new }
          let(:retired) { Object.new }
          let(:writer) { Object.new }
          let(:dom) { Object.new }
          let(:pending) { Object.new }
          let(:relaunch) { Object.new }
          let(:targets) { [['otter', 'o1', '/fixture/plum']] }
          let(:results) { [['otter', :ok, nil]] }
          let(:back) { Object.new }
          let(:known) { Object.new }

          before do
            stub(Back).new(anything, registry) { back }
            stub(back).call { false }
            stub(back).refused? { false }
            stub(Env).session { 'g1' }
            stub(Pending).new(words, retired, 'g1') { pending }
            stub(pending).call { targets }
            stub(Back).sessioned?(anything) { true }
            stub(Roster).new { writer }
            stub(registry).removed { [] }
            stub(registry).removed_rows { {} }
            stub(registry).roster { {} }
            stub(known).live { [] }
            stub(off).show { false }
          end

          def mock_unmarks
            targets.each do |name, _id, _folder|
              mock(writer).restore('dudes', name).ordered
            end
            mock(Relaunch).new(targets) { relaunch }.ordered
            stub(relaunch).call { results }
          end

          def refuse(*dudes)
            dudes.each do |name, id, _folder|
              stub(Back).sessioned?(id) { false }
              dont_allow(writer).restore('dudes', name)
            end
          end

          def dom_trash(given)
            trash = Object.new
            stub(Dom).new('plum', registry) { trash }
            stub(trash).call { given }
            stub(registry).retired { retired }
            stub(Retirement).new('plum', retired) { dom }
          end

          def exits_one
            expect { sut.call }.to raise_error(having_attributes(status: 1))
          end

          def prints(*lines)
            lines.each { |line| mock(Terminal).puts(line).ordered }
          end
        end
      end
    end
  end
end
